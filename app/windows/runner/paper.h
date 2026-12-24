#ifndef RUNNER_PAPER_H_
#define RUNNER_PAPER_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>

// Answers the app's "vonky/paper" calls: opens a web link in the browser, and
// hands a picture of a receipt to Windows' own print and share windows.
// |window| is the app's window, which those open over.
std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> CreatePaper(
    flutter::BinaryMessenger* messenger, HWND window);

#endif  // RUNNER_PAPER_H_
