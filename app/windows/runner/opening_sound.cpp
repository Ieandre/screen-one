#include "opening_sound.h"

#include <flutter/standard_method_codec.h>

#include <utility>
#include <variant>

namespace {

constexpr const DWORD kSampleRate = 48000;
constexpr const WORD kChannels = 2;
constexpr const WORD kBitsPerSample = 16;

flutter::EncodableValue Answer(const std::optional<int>& latency) {
  return latency ? flutter::EncodableValue(*latency)
                 : flutter::EncodableValue();
}

}  // namespace

OpeningSound::OpeningSound(flutter::BinaryMessenger* messenger)
    : channel_(
          std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
              messenger, "org.screenone.app/sound",
              &flutter::StandardMethodCodec::GetInstance())) {
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "prepare") {
          const auto* samples =
              std::get_if<flutter::EncodableMap>(call.arguments());
          result->Success(
              Answer(samples ? Prepare(*samples) : std::nullopt));
        } else if (call.method_name() == "play") {
          const auto* name = std::get_if<std::string>(call.arguments());
          result->Success(Answer(name ? Play(*name) : std::nullopt));
        } else if (call.method_name() == "release") {
          Release();
          result->Success();
        } else {
          result->NotImplemented();
        }
      });
}

OpeningSound::~OpeningSound() {
  channel_->SetMethodCallHandler(nullptr);
  Release();
}

std::optional<int> OpeningSound::Prepare(
    const flutter::EncodableMap& samples) {
  Release();
  if (FAILED(::XAudio2Create(&engine_)) ||
      FAILED(engine_->CreateMasteringVoice(&output_))) {
    Release();
    return std::nullopt;
  }
  WAVEFORMATEX format{};
  format.wFormatTag = WAVE_FORMAT_PCM;
  format.nChannels = kChannels;
  format.nSamplesPerSec = kSampleRate;
  format.wBitsPerSample = kBitsPerSample;
  format.nBlockAlign = kChannels * kBitsPerSample / 8;
  format.nAvgBytesPerSec = kSampleRate * format.nBlockAlign;
  for (const auto& [key, value] : samples) {
    const auto* name = std::get_if<std::string>(&key);
    const auto* bytes = std::get_if<std::vector<uint8_t>>(&value);
    if (name == nullptr || bytes == nullptr) {
      continue;
    }
    Cue& cue = cues_[*name];
    cue.samples = *bytes;
    XAUDIO2_BUFFER buffer{};
    buffer.Flags = XAUDIO2_END_OF_STREAM;
    buffer.AudioBytes = static_cast<UINT32>(cue.samples.size());
    buffer.pAudioData = cue.samples.data();
    if (FAILED(engine_->CreateSourceVoice(&cue.voice, &format)) ||
        FAILED(cue.voice->SubmitSourceBuffer(&buffer))) {
      Release();
      return std::nullopt;
    }
  }
  return Latency();
}

std::optional<int> OpeningSound::Play(const std::string& name) {
  const auto cue = cues_.find(name);
  if (cue == cues_.end() || FAILED(cue->second.voice->Start())) {
    return std::nullopt;
  }
  return Latency();
}

void OpeningSound::Release() {
  for (auto& [name, cue] : cues_) {
    if (cue.voice != nullptr) {
      cue.voice->DestroyVoice();
    }
  }
  cues_.clear();
  if (output_ != nullptr) {
    output_->DestroyVoice();
    output_ = nullptr;
  }
  engine_.Reset();
}

int OpeningSound::Latency() const {
  XAUDIO2_PERFORMANCE_DATA performance{};
  engine_->GetPerformanceData(&performance);
  XAUDIO2_VOICE_DETAILS details{};
  output_->GetVoiceDetails(&details);
  if (details.InputSampleRate == 0) {
    return 0;
  }
  return static_cast<int>(performance.CurrentLatencyInSamples * 1000ull /
                          details.InputSampleRate);
}
