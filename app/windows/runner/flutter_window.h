#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>

#include <memory>
#include <optional>

#include "opening_sound.h"
#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // Answers the channel `org.screenone.app/window`: the full screen, for the
  // buttons of the player.
  void RegisterWindowChannel();

  bool IsFullScreen() const;

  // Covers the monitor, taskbar included, or gives the window back.
  void SetFullScreen(bool enabled);

  // Puts the window where it was closed the last time.
  void RestorePlacement();

  void SavePlacement();

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;

  std::unique_ptr<OpeningSound> opening_sound_;

  // Where the window was before the full screen.
  std::optional<WINDOWPLACEMENT> windowed_;

  // How the window shows at first: as it was closed.
  int show_command_ = SW_SHOWNORMAL;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
