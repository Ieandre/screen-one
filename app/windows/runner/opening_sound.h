#ifndef RUNNER_OPENING_SOUND_H_
#define RUNNER_OPENING_SOUND_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>
#include <wrl/client.h>
#include <xaudio2.h>

#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

// Plays the sound of the opening, for `DeviceOpeningSound`: the Windows side
// of `org.screenone.app/sound`.
class OpeningSound {
 public:
  explicit OpeningSound(flutter::BinaryMessenger* messenger);
  ~OpeningSound();

  OpeningSound(const OpeningSound&) = delete;
  OpeningSound& operator=(const OpeningSound&) = delete;

 private:
  struct Cue {
    // XAudio2 reads them as they play: they live as long as the voice.
    std::vector<uint8_t> samples;
    IXAudio2SourceVoice* voice = nullptr;
  };

  // Loads the cues, by name. Without a sound output, there is no latency.
  std::optional<int> Prepare(const flutter::EncodableMap& samples);
  std::optional<int> Play(const std::string& name);
  void Release();

  // How long a sound takes to be heard, in milliseconds.
  int Latency() const;

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  Microsoft::WRL::ComPtr<IXAudio2> engine_;
  IXAudio2MasteringVoice* output_ = nullptr;
  std::map<std::string, Cue> cues_;
};

#endif  // RUNNER_OPENING_SOUND_H_
