#include "paper.h"

// Must come before the winrt headers, so they accept classic COM interfaces.
#include <unknwn.h>

#include <commdlg.h>
#include <flutter/standard_method_codec.h>
#include <shellapi.h>
#include <shlwapi.h>
#include <shobjidl_core.h>
#include <wincodec.h>
#include <winrt/Windows.ApplicationModel.DataTransfer.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Storage.Streams.h>
#include <winrt/Windows.Storage.h>

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

namespace {

namespace foundation = winrt::Windows::Foundation;
namespace storage = winrt::Windows::Storage;
namespace transfer = winrt::Windows::ApplicationModel::DataTransfer;

using Bytes = std::vector<uint8_t>;

// Opens |link| in the browser. Web links only.
bool Open(const std::string& link) {
  if (link.rfind("https://", 0) != 0 && link.rfind("http://", 0) != 0) {
    return false;
  }
  const std::wstring wide(winrt::to_hstring(link));
  const HINSTANCE opened = ::ShellExecuteW(nullptr, L"open", wide.c_str(),
                                           nullptr, nullptr, SW_SHOWNORMAL);
  // Anything up to 32 is an error code.
  return reinterpret_cast<INT_PTR>(opened) > 32;
}

struct Picture {
  UINT width = 0;
  UINT height = 0;
  // Four bytes a pixel (blue, green, red, unused), from the top row down.
  Bytes pixels;
};

// Reads a PNG and lays it on white, as paper is.
Picture Read(const Bytes& png) {
  const auto factory = winrt::create_instance<IWICImagingFactory>(
      CLSID_WICImagingFactory, CLSCTX_INPROC_SERVER);
  winrt::com_ptr<IStream> stream;
  stream.attach(::SHCreateMemStream(png.data(), static_cast<UINT>(png.size())));
  winrt::check_pointer(stream.get());
  winrt::com_ptr<IWICBitmapDecoder> decoder;
  winrt::check_hresult(factory->CreateDecoderFromStream(
      stream.get(), nullptr, WICDecodeMetadataCacheOnDemand, decoder.put()));
  winrt::com_ptr<IWICBitmapFrameDecode> frame;
  winrt::check_hresult(decoder->GetFrame(0, frame.put()));
  winrt::com_ptr<IWICFormatConverter> converter;
  winrt::check_hresult(factory->CreateFormatConverter(converter.put()));
  winrt::check_hresult(converter->Initialize(
      frame.get(), GUID_WICPixelFormat32bppPBGRA, WICBitmapDitherTypeNone,
      nullptr, 0.0, WICBitmapPaletteTypeCustom));

  Picture picture;
  winrt::check_hresult(converter->GetSize(&picture.width, &picture.height));
  const UINT row = picture.width * 4;
  picture.pixels.resize(static_cast<size_t>(row) * picture.height);
  winrt::check_hresult(
      converter->CopyPixels(nullptr, row, static_cast<UINT>(picture.pixels.size()),
                            picture.pixels.data()));
  // The torn edge is see-through, and would print black.
  for (size_t i = 0; i < picture.pixels.size(); i += 4) {
    const int white = 255 - picture.pixels[i + 3];
    for (size_t part = i; part < i + 3; part++) {
      picture.pixels[part] =
          static_cast<uint8_t>(std::min(255, picture.pixels[part] + white));
    }
  }
  return picture;
}

// Draws |picture| once on |page|, in the middle at the top: at its real size,
// or smaller when the paper is smaller, as on a till roll.
bool Draw(HDC page, const Picture& picture) {
  const double across = ::GetDeviceCaps(page, LOGPIXELSX);
  const double down = ::GetDeviceCaps(page, LOGPIXELSY);
  const double room = ::GetDeviceCaps(page, HORZRES) / across;
  const double length = ::GetDeviceCaps(page, VERTRES) / down;
  const double margin = std::min(0.5, room / 20);
  // Captured at three times its size, at 72 to the inch. In inches from here.
  const double full = picture.width / 3.0 / 72;
  const double tall = picture.height / 3.0 / 72;
  const double scale = std::min({1.0, (room - margin * 2) / full,
                                 (length - margin * 2) / tall});
  const int width = static_cast<int>(full * scale * across);
  const int height = static_cast<int>(tall * scale * down);
  const int left = static_cast<int>((room - full * scale) / 2 * across);
  const int top = static_cast<int>(margin * down);

  BITMAPINFO info = {};
  info.bmiHeader.biSize = sizeof(info.bmiHeader);
  info.bmiHeader.biWidth = static_cast<LONG>(picture.width);
  // Below zero means the first row is the top one.
  info.bmiHeader.biHeight = -static_cast<LONG>(picture.height);
  info.bmiHeader.biPlanes = 1;
  info.bmiHeader.biBitCount = 32;
  info.bmiHeader.biCompression = BI_RGB;

  DOCINFOW job = {};
  job.cbSize = sizeof(job);
  job.lpszDocName = L"Receipt";
  if (::StartDocW(page, &job) <= 0) {
    return false;
  }
  ::SetStretchBltMode(page, HALFTONE);
  ::SetBrushOrgEx(page, 0, 0, nullptr);
  const bool drawn =
      ::StartPage(page) > 0 &&
      ::StretchDIBits(page, left, top, width, height, 0, 0,
                      static_cast<int>(picture.width),
                      static_cast<int>(picture.height), picture.pixels.data(),
                      &info, DIB_RGB_COLORS, SRCCOPY) > 0 &&
      ::EndPage(page) > 0;
  if (!drawn) {
    ::AbortDoc(page);
    return false;
  }
  return ::EndDoc(page) > 0;
}

// Opens Windows' print window. Closing it without printing is not a problem.
bool Print(HWND window, const Bytes& png) {
  const Picture picture = Read(png);
  PRINTDLGW dialog = {};
  dialog.lStructSize = sizeof(dialog);
  dialog.hwndOwner = window;
  dialog.Flags = PD_RETURNDC | PD_NOPAGENUMS | PD_NOSELECTION |
                 PD_USEDEVMODECOPIESANDCOLLATE;
  const bool chosen = ::PrintDlgW(&dialog) != FALSE;
  const bool done = chosen ? dialog.hDC != nullptr && Draw(dialog.hDC, picture)
                           : ::CommDlgExtendedError() == 0;
  if (dialog.hDC != nullptr) {
    ::DeleteDC(dialog.hDC);
  }
  if (dialog.hDevMode != nullptr) {
    ::GlobalFree(dialog.hDevMode);
  }
  if (dialog.hDevNames != nullptr) {
    ::GlobalFree(dialog.hDevNames);
  }
  return done;
}

// Keeps the picture in the temporary folder, in place of the last one, for
// the chosen app to read. Gives back where it is.
std::wstring Keep(const Bytes& png) {
  wchar_t folder[MAX_PATH + 1] = {};
  winrt::check_bool(::GetTempPathW(MAX_PATH + 1, folder) > 0);
  const std::wstring path = std::wstring(folder) + L"Vonky receipt.png";
  winrt::file_handle file(::CreateFileW(path.c_str(), GENERIC_WRITE, 0, nullptr,
                                        CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL,
                                        nullptr));
  winrt::check_bool(static_cast<bool>(file));
  DWORD written = 0;
  winrt::check_bool(::WriteFile(file.get(), png.data(),
                                static_cast<DWORD>(png.size()), &written,
                                nullptr));
  return path;
}

// Fills in what is shared once Windows asks for it.
void Offer(const transfer::DataRequest& request, const std::wstring& path) {
  request.Data().Properties().Title(L"Receipt");
  const auto wait = request.GetDeferral();
  storage::StorageFile::GetFileFromPathAsync(path).Completed(
      [request, wait](
          const foundation::IAsyncOperation<storage::StorageFile>& found,
          foundation::AsyncStatus status) {
        if (status == foundation::AsyncStatus::Completed) {
          const storage::StorageFile file = found.GetResults();
          // Some apps take a file and some take a picture, so offer both.
          request.Data().SetStorageItems(
              winrt::single_threaded_vector<storage::IStorageItem>({file}));
          request.Data().SetBitmap(
              storage::Streams::RandomAccessStreamReference::CreateFromFile(
                  file));
        } else {
          request.FailWithDisplayText(L"The receipt could not be read.");
        }
        wait.Complete();
      });
}

// Opens Windows' share window with the receipt as a picture.
bool Share(HWND window, const Bytes& png) {
  // One listener at a time, or an earlier receipt would be offered too.
  static winrt::event_token listener;
  const std::wstring path = Keep(png);
  const auto shares =
      winrt::get_activation_factory<transfer::DataTransferManager,
                                    IDataTransferManagerInterop>();
  transfer::DataTransferManager manager{nullptr};
  winrt::check_hresult(shares->GetForWindow(
      window, winrt::guid_of<transfer::DataTransferManager>(),
      winrt::put_abi(manager)));
  if (listener) {
    manager.DataRequested(listener);
  }
  listener = manager.DataRequested(
      [path](const transfer::DataTransferManager&,
             const transfer::DataRequestedEventArgs& asked) {
        Offer(asked.Request(), path);
      });
  winrt::check_hresult(shares->ShowShareUIForWindow(window));
  return true;
}

}  // namespace

std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> CreatePaper(
    flutter::BinaryMessenger* messenger, HWND window) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "vonky/paper",
          &flutter::StandardMethodCodec::GetInstance());
  channel->SetMethodCallHandler(
      [window](const flutter::MethodCall<flutter::EncodableValue>& call,
               std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                   result) {
        const std::string& method = call.method_name();
        if (method != "open" && method != "print" && method != "share") {
          result->NotImplemented();
          return;
        }
        const auto* link = std::get_if<std::string>(call.arguments());
        const auto* png = std::get_if<Bytes>(call.arguments());
        bool done = false;
        try {
          if (method == "open") {
            done = link != nullptr && Open(*link);
          } else if (png != nullptr) {
            done = method == "print" ? Print(window, *png) : Share(window, *png);
          }
        } catch (const winrt::hresult_error&) {
          // Not a picture, or Windows could not open its window.
          done = false;
        }
        if (done) {
          result->Success();
        } else {
          result->Error("unavailable");
        }
      });
  return channel;
}
