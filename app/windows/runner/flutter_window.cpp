#include "flutter_window.h"

#include <flutter/standard_method_codec.h>
#include <flutter_windows.h>

#include <optional>
#include <variant>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr const wchar_t kSettingsKey[] = L"Software\\Screen One";
constexpr const wchar_t kPlacementValue[] = L"WindowPlacement";

// The smallest content, as on the Mac: below, the texts are too small.
constexpr const int kMinWidth = 960;
constexpr const int kMinHeight = 540;

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RestorePlacement();

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  RegisterWindowChannel();
  opening_sound_ = std::make_unique<OpeningSound>(
      flutter_controller_->engine()->messenger());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    ::ShowWindow(GetHandle(), show_command_);
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  window_channel_ = nullptr;
  opening_sound_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

void FlutterWindow::RegisterWindowChannel() {
  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "org.screenone.app/window",
          &flutter::StandardMethodCodec::GetInstance());
  window_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "isFullScreen") {
          result->Success(flutter::EncodableValue(IsFullScreen()));
        } else if (call.method_name() == "setFullScreen") {
          const bool* enabled = std::get_if<bool>(call.arguments());
          if (enabled != nullptr) {
            SetFullScreen(*enabled);
          }
          result->Success();
        } else {
          result->NotImplemented();
        }
      });
}

bool FlutterWindow::IsFullScreen() const { return windowed_.has_value(); }

void FlutterWindow::SetFullScreen(bool enabled) {
  HWND window = GetHandle();
  if (window == nullptr || enabled == IsFullScreen()) {
    return;
  }
  const LONG_PTR style = ::GetWindowLongPtr(window, GWL_STYLE);
  if (enabled) {
    WINDOWPLACEMENT placement{};
    placement.length = sizeof(placement);
    MONITORINFO monitor{};
    monitor.cbSize = sizeof(monitor);
    if (!::GetWindowPlacement(window, &placement) ||
        !::GetMonitorInfo(
            ::MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor)) {
      return;
    }
    windowed_ = placement;
    ::SetWindowLongPtr(window, GWL_STYLE, style & ~WS_OVERLAPPEDWINDOW);
    const RECT& area = monitor.rcMonitor;
    ::SetWindowPos(window, HWND_TOP, area.left, area.top,
                   area.right - area.left, area.bottom - area.top,
                   SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
  } else {
    const WINDOWPLACEMENT placement = *windowed_;
    windowed_.reset();
    ::SetWindowLongPtr(window, GWL_STYLE, style | WS_OVERLAPPEDWINDOW);
    ::SetWindowPlacement(window, &placement);
    ::SetWindowPos(window, nullptr, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER |
                       SWP_FRAMECHANGED);
  }
  if (window_channel_) {
    window_channel_->InvokeMethod(
        "fullScreenChanged",
        std::make_unique<flutter::EncodableValue>(enabled));
  }
}

void FlutterWindow::RestorePlacement() {
  WINDOWPLACEMENT placement{};
  DWORD size = sizeof(placement);
  if (::RegGetValue(HKEY_CURRENT_USER, kSettingsKey, kPlacementValue,
                    RRF_RT_REG_BINARY, nullptr, &placement,
                    &size) != ERROR_SUCCESS ||
      size != sizeof(placement) || placement.length != sizeof(placement)) {
    return;
  }
  if (placement.showCmd == SW_SHOWMAXIMIZED) {
    show_command_ = SW_SHOWMAXIMIZED;
  }
  // Hidden until the first frame. Off the screens left, Windows brings it
  // back on one.
  placement.showCmd = SW_HIDE;
  ::SetWindowPlacement(GetHandle(), &placement);
}

void FlutterWindow::SavePlacement() {
  WINDOWPLACEMENT placement{};
  placement.length = sizeof(placement);
  if (windowed_) {
    placement = *windowed_;
  } else if (!::GetWindowPlacement(GetHandle(), &placement)) {
    return;
  }
  ::RegSetKeyValue(HKEY_CURRENT_USER, kSettingsKey, kPlacementValue,
                   REG_BINARY, &placement, sizeof(placement));
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_GETMINMAXINFO: {
      const double scale = FlutterDesktopGetDpiForHWND(hwnd) / 96.0;
      RECT frame{0, 0, static_cast<LONG>(kMinWidth * scale),
                 static_cast<LONG>(kMinHeight * scale)};
      ::AdjustWindowRectExForDpi(&frame, WS_OVERLAPPEDWINDOW, FALSE, 0,
                                 FlutterDesktopGetDpiForHWND(hwnd));
      auto info = reinterpret_cast<MINMAXINFO*>(lparam);
      info->ptMinTrackSize.x = frame.right - frame.left;
      info->ptMinTrackSize.y = frame.bottom - frame.top;
      return 0;
    }

    case WM_CLOSE:
      SavePlacement();
      break;

    case WM_ENDSESSION:
      if (wparam) {
        SavePlacement();
      }
      break;

    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
