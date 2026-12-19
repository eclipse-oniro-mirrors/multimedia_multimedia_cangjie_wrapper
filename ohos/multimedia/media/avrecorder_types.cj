/*
 * Copyright (c) 2026 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

// The Cangjie API is in Beta. For details on its capabilities and limitations, please refer to the README file.

package ohos.multimedia.media

import ohos.callback_invoke.Callback2Argument
import ohos.business_exception.BusinessException
import ohos.labels.APILevel

import std.deriving.Derive

/**
 * Enumerates the AVRecorder states. This enum is a Cangjie-specific type-safe alternative to the ArkTS
 * union type **AVRecorderState**.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum AVRecorderState {
    /**
     * The AVRecorder enters this state after createAVRecorder() is called, corresponding to the ArkTS
     * string literal **idle**. In this case, you can configure static properties such as the profile.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Idle
    |
    /**
     * The AVRecorder enters this state when prepare() is called in the idle state, corresponding to the
     * ArkTS string literal **prepared**. In this case, the recording engine has prepared the resources.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Prepared
    |
    /**
     * The AVRecorder enters this state when start() is called in the prepared state, corresponding to the
     * ArkTS string literal **started**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Started
    |
    /**
     * The AVRecorder enters this state when pause() is called in the started state, corresponding to the
     * ArkTS string literal **paused**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Paused
    |
    /**
     * The AVRecorder enters this state when stop() is called in the started or paused state, corresponding
     * to the ArkTS string literal **stopped**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Stopped
    |
    /**
     * The AVRecorder enters this state when release() is called, corresponding to the ArkTS string literal
     * **released**. The recording engine associated with the AVRecorder instance is destroyed, and the
     * recording process ends. This is the final state.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Released
    |
    /**
     * The AVRecorder enters this state when an irreversible error occurs in the recording engine,
     * corresponding to the ArkTS string literal **error**. You can call reset() to reset the properties or
     * call release() to destroy the recording engine.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Error
    | ...

    static func parse(value: String): AVRecorderState {
        match (value) {
            case "idle" => AVRecorderState.Idle
            case "prepared" => AVRecorderState.Prepared
            case "started" => AVRecorderState.Started
            case "paused" => AVRecorderState.Paused
            case "stopped" => AVRecorderState.Stopped
            case "released" => AVRecorderState.Released
            case "error" => AVRecorderState.Error
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The state is not supported.")
        }
    }
}

/**
 * Defines the type of the callback invoked to report the AVRecorder state change.
 */
public type OnAVRecorderStateChangeHandler = Callback2Argument<AVRecorderState, StateChangeReason>

/**
 * Enumerates the container format types (CFTs).
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum ContainerFormatType {
    /**
     * Video container format MP4.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftMpeg4
    |
    /**
     * Audio container format M4A.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftMpeg4a
    |
    /**
     * Audio container format MP3.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftMp3
    |
    /**
     * Audio container format WAV.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftWav
    |
    /**
     * Audio container format AMR.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftAmr
    |
    /**
     * Audio container format AAC. The default format is ADTS frame header.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftAac
    | ...

    static func stringValue(formatType: ContainerFormatType): String {
        match (formatType) {
            case ContainerFormatType.CftMpeg4 => "mp4"
            case ContainerFormatType.CftMpeg4a => "m4a"
            case ContainerFormatType.CftMp3 => "mp3"
            case ContainerFormatType.CftWav => "wav"
            case ContainerFormatType.CftAmr => "amr"
            case ContainerFormatType.CftAac => "aac"
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: String): ContainerFormatType {
        match (value) {
            case "mp4" => ContainerFormatType.CftMpeg4
            case "m4a" => ContainerFormatType.CftMpeg4a
            case "mp3" => ContainerFormatType.CftMp3
            case "wav" => ContainerFormatType.CftWav
            case "amr" => ContainerFormatType.CftAmr
            case "aac" => ContainerFormatType.CftAac
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the codec MIME types.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum CodecMimeType {
    /**
     * Video in H.263 format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoH263
    |
    /**
     * Video in AVC format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoAvc
    |
    /**
     * Video in MPEG-2 format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoMpeg2
    |
    /**
     * Video in MPEG-4 format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoMpeg4
    |
    /**
     * Video in VP8 format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoVp8
    |
    /**
     * Audio in MP4A-LATM format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioAac
    |
    /**
     * Audio in Vorbis format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioVorbis
    |
    /**
     * Audio in FLAC format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioFlac
    |
    /**
     * Video in H.265 format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoHevc
    |
    /**
     * Audio in MPEG format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioMp3
    |
    /**
     * Audio in G.711 μ-law format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioG711mu
    |
    /**
     * Audio in AMR-NB format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioAmrNb
    |
    /**
     * Audio in AMR-WB format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioAmrWb
    |
    /**
     * Audio in raw streams format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioRaw
    | ...

    static func stringValue(codecMime: CodecMimeType): String {
        match (codecMime) {
            case CodecMimeType.VideoH263 => "video/h263"
            case CodecMimeType.VideoAvc => "video/avc"
            case CodecMimeType.VideoMpeg2 => "video/mpeg2"
            case CodecMimeType.VideoMpeg4 => "video/mp4v-es"
            case CodecMimeType.VideoVp8 => "video/x-vnd.on2.vp8"
            case CodecMimeType.AudioAac => "audio/mp4a-latm"
            case CodecMimeType.AudioVorbis => "audio/vorbis"
            case CodecMimeType.AudioFlac => "audio/flac"
            case CodecMimeType.VideoHevc => "video/hevc"
            case CodecMimeType.AudioMp3 => "audio/mpeg"
            case CodecMimeType.AudioG711mu => "audio/g711mu"
            case CodecMimeType.AudioAmrNb => "audio/3gpp"
            case CodecMimeType.AudioAmrWb => "audio/amr-wb"
            case CodecMimeType.AudioRaw => "audio/raw"
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: String): CodecMimeType {
        match (value) {
            case "video/h263" => CodecMimeType.VideoH263
            case "video/avc" => CodecMimeType.VideoAvc
            case "video/mpeg2" => CodecMimeType.VideoMpeg2
            case "video/mp4v-es" => CodecMimeType.VideoMpeg4
            case "video/x-vnd.on2.vp8" => CodecMimeType.VideoVp8
            case "audio/mp4a-latm" => CodecMimeType.AudioAac
            case "audio/vorbis" => CodecMimeType.AudioVorbis
            case "audio/flac" => CodecMimeType.AudioFlac
            case "video/hevc" => CodecMimeType.VideoHevc
            case "audio/mpeg" => CodecMimeType.AudioMp3
            case "audio/g711mu" => CodecMimeType.AudioG711mu
            case "audio/3gpp" => CodecMimeType.AudioAmrNb
            case "audio/amr-wb" => CodecMimeType.AudioAmrWb
            case "audio/raw" => CodecMimeType.AudioRaw
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the audio source types for video recording.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum AudioSourceType {
    /**
     * Default audio input source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeDefault
    |
    /**
     * Microphone audio input source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeMic
    |
    /**
     * Audio source in speech recognition scenarios.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeVoiceRecognition
    |
    /**
     * Voice communication source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeVoiceCommunication
    |
    /**
     * Voice message source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeVoiceMessage
    |
    /**
     * Audio source in camera recording scenarios.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeCamcorder
    | ...

    static func value(sourceType: AudioSourceType): Int32 {
        match (sourceType) {
            case AudioSourceType.AudioSourceTypeDefault => 0
            case AudioSourceType.AudioSourceTypeMic => 1
            case AudioSourceType.AudioSourceTypeVoiceRecognition => 2
            case AudioSourceType.AudioSourceTypeVoiceCommunication => 7
            case AudioSourceType.AudioSourceTypeVoiceMessage => 10
            case AudioSourceType.AudioSourceTypeCamcorder => 13
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): AudioSourceType {
        match (value) {
            case 0 => AudioSourceType.AudioSourceTypeDefault
            case 1 => AudioSourceType.AudioSourceTypeMic
            case 2 => AudioSourceType.AudioSourceTypeVoiceRecognition
            case 7 => AudioSourceType.AudioSourceTypeVoiceCommunication
            case 10 => AudioSourceType.AudioSourceTypeVoiceMessage
            case 13 => AudioSourceType.AudioSourceTypeCamcorder
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the video source types for video recording.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum VideoSourceType {
    /**
     * The input surface carries raw data.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    VideoSourceTypeSurfaceYuv
    |
    /**
     * The input surface carries ES data.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    VideoSourceTypeSurfaceEs
    | ...

    static func value(sourceType: VideoSourceType): Int32 {
        match (sourceType) {
            case VideoSourceType.VideoSourceTypeSurfaceYuv => 0
            case VideoSourceType.VideoSourceTypeSurfaceEs => 1
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): VideoSourceType {
        match (value) {
            case 0 => VideoSourceType.VideoSourceTypeSurfaceYuv
            case 1 => VideoSourceType.VideoSourceTypeSurfaceEs
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the modes for creating media files.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum FileGenerationMode {
    /**
     * The application creates a media file in the sandbox.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AppCreate
    |
    /**
     * The system creates a media file. Currently, this mode takes effect only in camera recording scenarios. The URL
     * set by the application is ignored.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AutoCreateCameraScene
    | ...

    static func value(mode: FileGenerationMode): Int32 {
        match (mode) {
            case FileGenerationMode.AppCreate => 0
            case FileGenerationMode.AutoCreateCameraScene => 1
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): FileGenerationMode {
        match (value) {
            case 0 => FileGenerationMode.AppCreate
            case 1 => FileGenerationMode.AutoCreateCameraScene
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

class EncoderInfoImpl {
    var mimeType_: CodecMimeType = CodecMimeType.AudioAac
    var bitRate_: ?EncoderInfoRange = None
    var frameRate_: ?EncoderInfoRange = None
    var width_: ?EncoderInfoRange = None
    var height_: ?EncoderInfoRange = None
    var channels_: ?EncoderInfoRange = None
    var sampleRate_: ?Array<Int32> = None
    var encoderType_: String = ""
}

/**
 * Describes the information about an encoder.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class EncoderInfo {
    private var encoderInfoImpl: EncoderInfoImpl = EncoderInfoImpl()

    /**
     * MIME type of the encoder.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop mimeType: CodecMimeType {
        get() {
            return encoderInfoImpl.mimeType_
        }
        set(value) {
            encoderInfoImpl.mimeType_ = value
        }
    }

    /**
     * Bit rate range of the encoder, with the minimum and maximum bit rates specified, in bit/s.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop bitRate: ?EncoderInfoRange {
        get() {
            return encoderInfoImpl.bitRate_
        }
        set(value) {
            encoderInfoImpl.bitRate_ = value
        }
    }

    /**
     * Video frame rate range, with the minimum and maximum frame rates specified, in fps.
     * This parameter is available only for video encoders.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop frameRate: ?EncoderInfoRange {
        get() {
            return encoderInfoImpl.frameRate_
        }
        set(value) {
            encoderInfoImpl.frameRate_ = value
        }
    }

    /**
     * Video frame width range, with the minimum and maximum widths specified, in px.
     * This parameter is available only for video encoders.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop width: ?EncoderInfoRange {
        get() {
            return encoderInfoImpl.width_
        }
        set(value) {
            encoderInfoImpl.width_ = value
        }
    }

    /**
     * Video frame height range, with the minimum and maximum heights specified, in px.
     * This parameter is available only for video encoders.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop height: ?EncoderInfoRange {
        get() {
            return encoderInfoImpl.height_
        }
        set(value) {
            encoderInfoImpl.height_ = value
        }
    }

    /**
     * Number of audio channels for the audio capturer, with the minimum and maximum numbers of audio channels
     * specified.
     * This parameter is available only for audio encoders.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop channels: ?EncoderInfoRange {
        get() {
            return encoderInfoImpl.channels_
        }
        set(value) {
            encoderInfoImpl.channels_ = value
        }
    }

    /**
     * Audio sampling rate, including all available audio sampling rates, in Hz. The value depends on the
     * encoder type,
     * and this parameter is available only for audio encoders.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop sampleRate: ?Array<Int32> {
        get() {
            return encoderInfoImpl.sampleRate_
        }
        set(value) {
            encoderInfoImpl.sampleRate_ = value
        }
    }

    /**
     * Encoder type. The value **audio** means an audio encoder, and **video** means a video encoder.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop encoderType: String {
        get() {
            return encoderInfoImpl.encoderType_
        }
        set(value) {
            encoderInfoImpl.encoderType_ = value
        }
    }
}

class EncoderInfoRangeImpl {
    var min_: Int32 = 0
    var max_: Int32 = 0
}

/**
 * Provides EncoderInfoRange with lower and upper limit.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class EncoderInfoRange {
    private var rangeImpl: EncoderInfoRangeImpl = EncoderInfoRangeImpl()

    /**
     * Minimum value.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop min: Int32 {
        get() {
            return rangeImpl.min_
        }
        set(value) {
            rangeImpl.min_ = value
        }
    }

    /**
     * Maximum value.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop max: Int32 {
        get() {
            return rangeImpl.max_
        }
        set(value) {
            rangeImpl.max_ = value
        }
    }
}

class AVRecorderProfileImpl {
    var audioBitrate_: ?Int32 = None
    var audioChannels_: ?Int32 = None
    var audioCodec_: ?CodecMimeType = None
    var audioSampleRate_: ?Int32 = None
    var fileFormat_: ContainerFormatType = ContainerFormatType.CftMpeg4
    var videoBitrate_: ?Int32 = None
    var videoCodec_: ?CodecMimeType = None
    var videoFrameWidth_: ?Int32 = None
    var videoFrameHeight_: ?Int32 = None
    var videoFrameRate_: ?Int32 = None
    var isHdr_: ?Bool = None
    var enableTemporalScale_: ?Bool = None
}

/**
 * Describes the audio and video recording profile.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class AVRecorderProfile {
    private var avRecorderProfileImpl: AVRecorderProfileImpl = AVRecorderProfileImpl()

    /**
     * Audio encoding bit rate, in bit/s. This parameter is mandatory for audio recording.<br>Supported bit
     * rate ranges:
     * <br>- Range [32000 - 500000] for the AAC encoding format.<br>- Range [64000] for the G.711 μ-law
     * encoding format.
     * <br>- Range [8000, 16000, 32000, 40000, 48000, 56000, 64000, 80000, 96000, 112000, 128000, 160000, 192000,
     * 224000, 256000, 320000] for the MP3 encoding format.<br>When the MP3 encoding format is used,
     * the mapping between the sampling rate and bit rate is as follows:<br>- When the sampling rate is lower than
     * 16 kHZ, the bit rate range is [8000 - 64000].<br>- When the sampling rate ranges from 16 kHz to 32 kHz,
     * the bit rate range is [8000 - 160000].<br>- When the sampling rate is greater than 32 kHz, the bit rate range
     * is [32000 - 320000].<br>- Range [4750, 5150, 5900, 6700, 7400, 7950, 10200, 12200] for
     * the AMR-NB encoding format.<br>- Range [6600, 8850, 12650, 14250, 15850, 18250, 19850, 23050, 23850] for the
     * AMR-WB encoding format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop audioBitrate: ?Int32 {
        get() {
            return avRecorderProfileImpl.audioBitrate_
        }
        set(value) {
            avRecorderProfileImpl.audioBitrate_ = value
        }
    }

    /**
     * Number of audio channels. This parameter is mandatory for audio recording.<br>- Range [1 - 2] for the
     * AAC encoding format.<br>- Range [1] for the G.711 μ-law encoding format.<br>- Range [1 - 2] for the
     * MP3 encoding
     * format.<br>- Range [1] for the AMR-NB and AMR-WB encoding formats.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop audioChannels: ?Int32 {
        get() {
            return avRecorderProfileImpl.audioChannels_
        }
        set(value) {
            avRecorderProfileImpl.audioChannels_ = value
        }
    }

    /**
     * Audio encoding format. This parameter is mandatory for audio recording. Currently, AUDIO_AAC, AUDIO_MP3,
     * AUDIO_G711MU, AUDIO_AMR_NB, and AUDIO_AMR_WB are supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop audioCodec: ?CodecMimeType {
        get() {
            return avRecorderProfileImpl.audioCodec_
        }
        set(value) {
            avRecorderProfileImpl.audioCodec_ = value
        }
    }

    /**
     * Audio sampling rate, in Hz. This parameter is mandatory for audio recording.<br>Supported sampling rate ranges:
     * <br>- Range [8000, 11025, 12000, 16000, 22050, 24000, 32000, 44100, 48000, 64000, 88200, 96000] for the AAC
     * encoding format.<br>- Range [8000] for the G.711 μ-law encoding format.<br>- Range [8000, 11025, 12000, 16000,
     * 22050, 24000, 32000, 44100, 48000] for the MP3 encoding format.<br>- Range [8000] for the AMR-NB
     * encoding format.
     * <br>- Range [16000] for the AMR-WB encoding format.<br>Variable bit rate. The bit rate is for reference only.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop audioSampleRate: ?Int32 {
        get() {
            return avRecorderProfileImpl.audioSampleRate_
        }
        set(value) {
            avRecorderProfileImpl.audioSampleRate_ = value
        }
    }

    /**
     * Container format of a file. This parameter is mandatory. Currently, the MP4, M4A, MP3, WAV, AMR, and AAC
     * container formats are supported. The AUDIO_MP3 encoding format cannot be used in the MP4 container format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop fileFormat: ContainerFormatType {
        get() {
            return avRecorderProfileImpl.fileFormat_
        }
        set(value) {
            avRecorderProfileImpl.fileFormat_ = value
        }
    }

    /**
     * Video encoding bit rate, in bit/s. This parameter is mandatory for video recording. The value range is
     * [10000 - 100000000], in bit/s.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop videoBitrate: ?Int32 {
        get() {
            return avRecorderProfileImpl.videoBitrate_
        }
        set(value) {
            avRecorderProfileImpl.videoBitrate_ = value
        }
    }

    /**
     * Video encoding format. This parameter is mandatory for video recording.
     * Currently, VIDEO_AVC and VIDEO_HEVC is supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop videoCodec: ?CodecMimeType {
        get() {
            return avRecorderProfileImpl.videoCodec_
        }
        set(value) {
            avRecorderProfileImpl.videoCodec_ = value
        }
    }

    /**
     * Width of a video frame, in px. This parameter is mandatory for video recording. The value range is [176
     * - 4096].
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop videoFrameWidth: ?Int32 {
        get() {
            return avRecorderProfileImpl.videoFrameWidth_
        }
        set(value) {
            avRecorderProfileImpl.videoFrameWidth_ = value
        }
    }

    /**
     * Height of a video frame, in px. This parameter is mandatory for video recording. The value range is [144
     * - 4096].
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop videoFrameHeight: ?Int32 {
        get() {
            return avRecorderProfileImpl.videoFrameHeight_
        }
        set(value) {
            avRecorderProfileImpl.videoFrameHeight_ = value
        }
    }

    /**
     * Video frame rate, in fps. This parameter is mandatory for video recording. The value range is [1 - 60].
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop videoFrameRate: ?Int32 {
        get() {
            return avRecorderProfileImpl.videoFrameRate_
        }
        set(value) {
            avRecorderProfileImpl.videoFrameRate_ = value
        }
    }

    /**
     * HDR encoding. This parameter is optional for video recording. The default value is **false**, and there is no
     * requirement on the encoding format. When **isHdr** is set to **true**, the encoding format must be
     * **video/hevc**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop isHdr: ?Bool {
        get() {
            return avRecorderProfileImpl.isHdr_
        }
        set(value) {
            avRecorderProfileImpl.isHdr_ = value
        }
    }

    /**
     * Whether temporal layered encoding is supported. This parameter is optional for video recording. The
     * default value
     * is **false**. If this parameter is set to **true**, some frames in the video output streams can be skipped
     * without being encoded.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop enableTemporalScale: ?Bool {
        get() {
            return avRecorderProfileImpl.enableTemporalScale_
        }
        set(value) {
            avRecorderProfileImpl.enableTemporalScale_ = value
        }
    }
}

class AVRecorderConfigImpl {
    var audioSourceType_: ?AudioSourceType = None
    var videoSourceType_: ?VideoSourceType = None
    var profile_: AVRecorderProfile
    var url_: String
    var fileGenerationMode_: ?FileGenerationMode = None
    var metadata_: ?AVMetadata = None
    var maxDuration_: ?Int32 = None

    init(profile: AVRecorderProfile, url: String) {
        this.profile_ = profile
        this.url_ = url
    }
}

/**
 * Describes the audio and video recording parameters.
 *
 * The **audioSourceType** and **videoSourceType** parameters are used to distinguish audio-only recording,
 * video-only recording, and audio and video recording. For audio-only recording, set only **audioSourceType**.
 * For video-only recording, set only **videoSourceType**. For audio and video recording, set both **audioSourceType**
 * and **videoSourceType**.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class AVRecorderConfig {
    private var avRecorderConfigImpl: AVRecorderConfigImpl

    /**
     * Type of the audio source to record. This parameter is mandatory for audio recording.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop audioSourceType: ?AudioSourceType {
        get() {
            return avRecorderConfigImpl.audioSourceType_
        }
        set(value) {
            avRecorderConfigImpl.audioSourceType_ = value
        }
    }

    /**
     * Type of the video source to record. This parameter is mandatory for video recording.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop videoSourceType: ?VideoSourceType {
        get() {
            return avRecorderConfigImpl.videoSourceType_
        }
        set(value) {
            avRecorderConfigImpl.videoSourceType_ = value
        }
    }

    /**
     * Recording profile. This parameter is mandatory.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop profile: AVRecorderProfile {
        get() {
            return avRecorderConfigImpl.profile_
        }
        set(value) {
            avRecorderConfigImpl.profile_ = value
        }
    }

    /**
     * Recording output URL: fd://xx (fd number).<br>This parameter is mandatory.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop url: String {
        get() {
            return avRecorderConfigImpl.url_
        }
        set(value) {
            avRecorderConfigImpl.url_ = value
        }
    }

    /**
     * Mode for creating the file, which is used together with on('photoAssetAvailable').
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop fileGenerationMode: ?FileGenerationMode {
        get() {
            return avRecorderConfigImpl.fileGenerationMode_
        }
        set(value) {
            avRecorderConfigImpl.fileGenerationMode_ = value
        }
    }

    /**
     * Metadata. For details, see **AVMetadata**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop metadata: ?AVMetadata {
        get() {
            return avRecorderConfigImpl.metadata_
        }
        set(value) {
            avRecorderConfigImpl.metadata_ = value
        }
    }

    /**
     * Maximum recording duration, in seconds. The value range is [1, 2^31-1]. If an invalid value is provided,
     * it is reset to the maximum allowed duration. Once the recording reaches the specified duration,
     * it stops automatically and notifies via the **stateChange** callback that the recording has stopped:
     * AVRecorderState = 'stopped', StateChangeReason = BACKGROUND.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop maxDuration: ?Int32 {
        get() {
            return avRecorderConfigImpl.maxDuration_
        }
        set(value) {
            avRecorderConfigImpl.maxDuration_ = value
        }
    }

    /**
     * Constructs an AVRecorderConfig.
     *
     * @param { AVRecorderProfile } profile - Recording profile.
     * @param { String } url - Recording output URL.
     * @param { ?AudioSourceType } [audioSourceType] - Audio source type.
     * @param { ?VideoSourceType } [videoSourceType] - Video source type.
     * @param { ?FileGenerationMode } [fileGenerationMode] - File generation mode.
     * @param { ?AVMetadata } [metadata] - Recording metadata.
     * @param { ?Int32 } [maxDuration] - Maximum recording duration.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public init(
        profile: AVRecorderProfile,
        url: String,
        audioSourceType!: ?AudioSourceType = None,
        videoSourceType!: ?VideoSourceType = None,
        fileGenerationMode!: ?FileGenerationMode = None,
        metadata!: ?AVMetadata = None,
        maxDuration!: ?Int32 = None
    ) {
        this.avRecorderConfigImpl = AVRecorderConfigImpl(profile, url)
        this.avRecorderConfigImpl.audioSourceType_ = audioSourceType
        this.avRecorderConfigImpl.videoSourceType_ = videoSourceType
        this.avRecorderConfigImpl.fileGenerationMode_ = fileGenerationMode
        this.avRecorderConfigImpl.metadata_ = metadata
        this.avRecorderConfigImpl.maxDuration_ = maxDuration
    }
}
