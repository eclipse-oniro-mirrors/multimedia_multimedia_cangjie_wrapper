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

import ohos.array_buffer.ArrayBuffer
import ohos.callback_invoke.{Callback1Argument, Callback2Argument, Callback3ArgumentWithReturn}
import ohos.business_exception.BusinessException
import ohos.labels.APILevel

import std.collection.HashMap
import std.deriving.Derive

class AVDataSrcDescriptorImpl {
    var fileSize_: Int64
    var callback_: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32>

    init(fileSize: Int64, callback: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32>) {
        this.fileSize_ = fileSize
        this.callback_ = callback
    }
}

/**
 * Defines the descriptor of an audio and video file, which is used in DataSource playback mode.
 * Use scenario: An application can create a playback instance and start playback before it finishes
 * downloading the audio and video resources.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer"
]
public class AVDataSrcDescriptor {
    private var avDataSrcDescriptorImpl: AVDataSrcDescriptorImpl

    /**
     * Size of the file, in bytes. The value **-1** means the file size is unknown. In this case,
     * seek and setSpeed cannot be executed, loop cannot be set, and replay is not supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop fileSize: Int64 {
        get() {
            return avDataSrcDescriptorImpl.fileSize_
        }
        set(value) {
            avDataSrcDescriptorImpl.fileSize_ = value
        }
    }

    /**
     * Callback function implemented by users, which is used to fill data: **buffer** specifies the
     * buffer to fill, **length** specifies the stream length that the player wants to obtain, and
     * **pos** specifies the start position of the stream that the player wants to obtain. **pos**
     * is an optional parameter and is not used when **fileSize** is set to **-1**. The return value
     * is the length of the data to be filled: **-1** indicates that the end of the stream is
     * reached, and **-2** indicates that an unrecoverable error has been encountered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop callback: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32> {
        get() {
            return avDataSrcDescriptorImpl.callback_
        }
        set(value) {
            avDataSrcDescriptorImpl.callback_ = value
        }
    }

    /**
     * AVDataSrcDescriptor constructor.
     *
     * @param { Int64 } fileSize - Size of the file, in bytes. The value **-1** means the file size is unknown.
     * @param { Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32> } callback - Callback function
     *     implemented by users, which is used to fill data.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public init(
        fileSize: Int64,
        callback: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32>
    ) {
        this.avDataSrcDescriptorImpl = AVDataSrcDescriptorImpl(fileSize, callback)
    }
}

/**
 * Describes the state of the AVPlayer. Your application can proactively obtain the AVPlayer state through the
 * **state** property or obtain the reported AVPlayer state by subscribing to the **stateChange** event. For details
 * about the rules for state transition, see Audio Playback.
 *
 * This enum is a Cangjie-specific type-safe alternative to the ArkTS union type **AVPlayerState**, which is
 * composed of string literals. Each member maps to the ArkTS string literal of the same semantics.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer"
]
public enum AVPlayerState {
    /**
     * The AVPlayer enters this state after createAVPlayer(callback: AsyncCallback<AVPlayer>) or reset() is called, corresponding to the ArkTS
     * string literal **idle**.
     * In case createAVPlayer(callback: AsyncCallback<AVPlayer>) is used, all properties are set to their default values.
     * In case reset() is called, the **url**, **fdSrc**, or **dataSrc** property and the **loop** property are
     * reset, and other properties are retained.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Idle
    |
    /**
     * The AVPlayer enters this state after the **url** or **fdSrc** property is set in the idle state,
     * corresponding to the ArkTS string literal **initialized**. In this case, you can configure static
     * properties such as the window and audio.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Initialized
    |
    /**
     * The AVPlayer enters this state when prepare() is called in the initialized state, corresponding to the
     * ArkTS string literal **prepared**. In this case, the playback engine has prepared the resources.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Prepared
    |
    /**
     * The AVPlayer enters this state when play() is called in the prepared, paused, or completed state,
     * corresponding to the ArkTS string literal **playing**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Playing
    |
    /**
     * The AVPlayer enters this state when pause() is called in the playing state, corresponding to the ArkTS
     * string literal **paused**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Paused
    |
    /**
     * The AVPlayer enters this state when a media asset finishes playing and loop playback is not set
     * (no **loop = true**), corresponding to the ArkTS string literal **completed**. In this case, if play() is
     * called, the AVPlayer enters the playing state and replays the media asset; if stop() is called, the AVPlayer
     * enters the stopped state.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Completed
    |
    /**
     * The AVPlayer enters this state when stop() is called in the prepared, playing, paused, or completed state,
     * corresponding to the ArkTS string literal **stopped**. In this case, the playback engine retains the
     * properties but releases the memory resources. You can call prepare() to prepare the resources again, call
     * reset() to reset the properties, or call release() to destroy the playback engine.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Stopped
    |
    /**
     * The AVPlayer enters this state when release() is called, corresponding to the ArkTS string literal
     * **released**. The playback engine associated with the AVPlayer instance is destroyed, and the playback
     * process ends. This is the final state.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Released
    |
    /**
     * The AVPlayer enters this state when an irreversible error occurs in the playback engine, corresponding to
     * the ArkTS string literal **error**. You can call reset() to reset the properties or call release() to
     * destroy the playback engine. For details about the error codes, see Media Error Codes.
     *
     * **NOTE**
     *
     * Distinguishing the error state from the onError event:
     *
     * 1. When the AVPlayer enters the error state, the onError event is triggered. You can obtain the
     * detailed error information through this event.
     * 2. When the AVPlayer enters the error state, the playback service stops. This requires the client to
     * design a fault tolerance mechanism to call reset() or release().
     * 3. The client receives the onError event but the AVPlayer does not enter the error state. This
     * situation occurs due to either of the following reasons:
     * Cause 1: The client calls an API in an incorrect state or passes in an incorrect parameter, and the
     * AVPlayer intercepts the call. If this is the case, the client must correct its code logic.
     * Cause 2: A stream error is detected during playback. As a result, the container and decoding are abnormal
     * for a short period of time, but continuous playback and playback control operations are not affected. If
     * this is the case, the client does not need to design a fault tolerance mechanism.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Error
    | ...

    static func parse(value: String): AVPlayerState {
        match (value) {
            case "idle" => AVPlayerState.Idle
            case "initialized" => AVPlayerState.Initialized
            case "prepared" => AVPlayerState.Prepared
            case "playing" => AVPlayerState.Playing
            case "paused" => AVPlayerState.Paused
            case "completed" => AVPlayerState.Completed
            case "stopped" => AVPlayerState.Stopped
            case "released" => AVPlayerState.Released
            case "error" => AVPlayerState.Error
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The state is not supported.")
        }
    }
}

/**
 * Enumerates the video scale modes.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
]
public enum VideoScaleType {
    /**
     * Default mode. The video will be stretched to fit the window.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
    ]
    VideoScaleTypeFit
    |
    /**
     * Maintains the video's aspect ratio, and scales to fill the shortest side of the window, with the longer side
     * cropped.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
    ]
    VideoScaleTypeFitCrop
    |
    /**
     * Maintains the video's aspect ratio, and scales to fill the longer side of the window, with the shorter side
     * centered and unfilled parts left black.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
    ]
    VideoScaleTypeScaledAspect
    | ...

    static func value(scaleType: VideoScaleType): Int32 {
        match (scaleType) {
            case VideoScaleType.VideoScaleTypeFit => 0
            case VideoScaleType.VideoScaleTypeFitCrop => 1
            case VideoScaleType.VideoScaleTypeScaledAspect => 2
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): VideoScaleType {
        match (value) {
            case 0 => VideoScaleType.VideoScaleTypeFit
            case 1 => VideoScaleType.VideoScaleTypeFitCrop
            case 2 => VideoScaleType.VideoScaleTypeScaledAspect
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the video playback seek modes, which can be passed in the **seek** API.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum SeekMode {
    /**
     * Seeks to the next key frame at the specified position. You are advised to use this value for the rewind
     * operation.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekNextSync
    |
    /**
     * Seeks to the previous key frame at the specified position. You are advised to use this value for the fast-forward
     * operation.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekPrevSync
    |
    /**
     * Seeks to the frame closest to the specified position. You are advised to use this value for accurate seek.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekClosest
    |
    /**
     * Offers a smooth and fluid visual experience for seeking. Applications can use a progress bar component to
     * continuously invoke the **seek** method, and the AVPlayer will update the video frames smoothly in response to
     * these calls.
     *
     * Applications can call
     * isSeekContinuousSupported to check
     * whether the video source supports this seeking mode.
     *
     * If the video source does not support this mode, calling **seek** will result in an
     * **AVERR_SEEK_CONTINUOUS_UNSUPPORTED** error (see AVErrorCode), and the smoothness of
     * frame updates will be compromised.
     *
     * This seek mode does not trigger the
     * on('seekDone')
     * event.
     *
     * To exit this seeking mode, applications must call **seek(-1, SeekMode.SeekContinuous)** to end the seeking
     * process.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekContinuous
    | ...

    static func value(mode: SeekMode): Int32 {
        match (mode) {
            case SeekMode.SeekNextSync => 0
            case SeekMode.SeekPrevSync => 1
            case SeekMode.SeekClosest => 2
            case SeekMode.SeekContinuous => 3
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): SeekMode {
        match (value) {
            case 0 => SeekMode.SeekNextSync
            case 1 => SeekMode.SeekPrevSync
            case 2 => SeekMode.SeekClosest
            case 3 => SeekMode.SeekContinuous
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the **selectTrack** modes for video playback.
 *
 * SwitchMode can be passed as a parameter through the **selectTrack** method. Currently, both DASH and HLS video
 * tracks support this extended parameter.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum SwitchMode {
    /**
     * Smooth playback is ensured after the switching. This mode has a delay, that is, the switching does not take
     * effect immediately.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Smooth
    |
    /**
     * The playback starts from the start position of the current segment after the switching. In this mode, the
     * switching takes effect immediately and repeated playback may occur.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Segment
    |
    /**
     * The playback starts from the frame closest to the current playback time. In this mode, the switching takes effect
     * immediately, and the playback is suspended for 3s to 5s and then resumed.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Closest
    | ...

    static func value(mode: SwitchMode): Int32 {
        match (mode) {
            case SwitchMode.Smooth => 0
            case SwitchMode.Segment => 1
            case SwitchMode.Closest => 2
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): SwitchMode {
        match (value) {
            case 0 => SwitchMode.Smooth
            case 1 => SwitchMode.Segment
            case 2 => SwitchMode.Closest
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the media types.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum MediaType {
    /**
     * The media type is not supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeUnsupported
    |
    /**
     * Media.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeAud
    |
    /**
     * Video.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeVid
    |
    /**
     * Subtitle.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeSubtitle
    |
    /**
     * Attachment information (for example, an embedded external file).
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeAttachment
    |
    /**
     * Data.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeData
    |
    /**
     * Metadata with a timestamp.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeTimedMetadata
    |
    /**
     * Auxiliary (track) information.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeAuxiliary
    | ...

    static func value(mediaType: MediaType): Int32 {
        match (mediaType) {
            case MediaType.MediaTypeUnsupported => -1
            case MediaType.MediaTypeAud => 0
            case MediaType.MediaTypeVid => 1
            case MediaType.MediaTypeSubtitle => 2
            case MediaType.MediaTypeAttachment => 3
            case MediaType.MediaTypeData => 4
            case MediaType.MediaTypeTimedMetadata => 5
            case MediaType.MediaTypeAuxiliary => 6
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): MediaType {
        match (value) {
            case -1 => MediaType.MediaTypeUnsupported
            case 0 => MediaType.MediaTypeAud
            case 1 => MediaType.MediaTypeVid
            case 2 => MediaType.MediaTypeSubtitle
            case 3 => MediaType.MediaTypeAttachment
            case 4 => MediaType.MediaTypeData
            case 5 => MediaType.MediaTypeTimedMetadata
            case 6 => MediaType.MediaTypeAuxiliary
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the buffering event types.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum BufferingInfoType {
    /**
     * Buffering starts. When this event is triggered, the player pauses the playback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferingStart
    |
    /**
     * Buffering ends. When this event is triggered, the player resumes the playback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferingEnd
    |
    /**
     * Buffering percentage. You can use this event to monitor the buffering status.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferingPercent
    |
    /**
     * Estimated duration, in ms, that the buffered data can be played. This event is triggered once the data change
     * amount in the buffer exceeds 500 ms. You can use this event to develop a progress bar.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CachedDuration
    | ...

    static func parse(value: Int32): BufferingInfoType {
        match (value) {
            case 1 => BufferingInfoType.BufferingStart
            case 2 => BufferingInfoType.BufferingEnd
            case 3 => BufferingInfoType.BufferingPercent
            case 4 => BufferingInfoType.CachedDuration
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Enumerates the playback description keys.
 */
@Derive[ToString, Equatable, Hashable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum PlaybackInfoKey {
    /**
     * IP address of the server. The corresponding key value type is string.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    ServerIpAddress
    |
    /**
     * Average download rate. The corresponding key value type is number, measured in bit/s.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AvgDownloadRate
    |
    /**
     * Download rate in one second. The corresponding key value type is number, measured in bit/s.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    DownloadRate
    |
    /**
     * Download status. The corresponding key value type is number. The value **1** means that the downloaded is in
     * progress, and **0** means that the download is complete.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    IsDownloading
    |
    /**
     * Duration that the cached data can be played. The corresponding key value type is number, measured in seconds.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferDuration
    | ...

    static func parse(value: Int32): PlaybackInfoKey {
        // C++ g_xxxCode: 0~4 matches the PlaybackInfoKey member order
        match (value) {
            case 0 => PlaybackInfoKey.ServerIpAddress
            case 1 => PlaybackInfoKey.AvgDownloadRate
            case 2 => PlaybackInfoKey.DownloadRate
            case 3 => PlaybackInfoKey.IsDownloading
            case 4 => PlaybackInfoKey.BufferDuration
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

/**
 * Describes the value type of a media description or playback info entry. This enum is a Cangjie-specific
 * type-safe alternative to the ArkTS **Object** value type used in index-signature interfaces such as
 * MediaDescription and PlaybackInfo.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum ValueType {
    /**
     * Indicates that the value is a 32-bit integer.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    INT(Int32)
    |
    /**
     * Indicates that the value is a 64-bit integer.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    INT64(Int64)
    |
    /**
     * Indicates that the value is a double-precision floating-point number.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    DOUBLE(Float64)
    |
    /**
     * Indicates that the value is a string.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    STRING(String)
    | ...
}

/**
 * Provides the container definition for media description key-value pairs. Each entry is a key-value pair,
 * and the key is defined in MediaDescriptionKey.
 *
 * This type is the Cangjie alternative to the ArkTS index-signature interface **MediaDescription**
 * ([key: string]: Object).
 */
public type MediaDescription = HashMap<String, ValueType>

/**
 * Provides player statistic info. Each entry is a key-value pair, and the key is defined in PlaybackInfoKey.
 *
 * This type is the Cangjie alternative to the ArkTS index-signature interface **PlaybackInfo**
 * (Record<string, Object>).
 */
public type PlaybackInfo = HashMap<PlaybackInfoKey, ValueType>

class PlaybackStrategyImpl {
    var preferredWidth_: ?UInt32 = None
    var preferredHeight_: ?UInt32 = None
    var preferredBufferDuration_: ?UInt32 = None
    var preferredHdr_: ?Bool = None
    var mutedMediaType_: ?MediaType = None
    var preferredAudioLanguage_: ?String = None
    var preferredSubtitleLanguage_: ?String = None
}

/**
 * Provides preferred playback settings for player.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class PlaybackStrategy {
    private var playbackStrategyImpl: PlaybackStrategyImpl = PlaybackStrategyImpl()

    /**
     * Choose a stream with width close to it.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop preferredWidth: ?UInt32 {
        get() {
            return playbackStrategyImpl.preferredWidth_
        }
        set(value) {
            playbackStrategyImpl.preferredWidth_ = value
        }
    }

    /**
     * Choose a stream with height close to it.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop preferredHeight: ?UInt32 {
        get() {
            return playbackStrategyImpl.preferredHeight_
        }
        set(value) {
            playbackStrategyImpl.preferredHeight_ = value
        }
    }

    /**
     * Chooses a preferred buffer duration.
     *
     * <p>The preferred buffer duration in the playback policy, is used to set the buffer size. For details,
     * see Online Video Frame Freezing Optimization Practice.</p>
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop preferredBufferDuration: ?UInt32 {
        get() {
            return playbackStrategyImpl.preferredBufferDuration_
        }
        set(value) {
            playbackStrategyImpl.preferredBufferDuration_ = value
        }
    }

    /**
     * If true, the player should choose HDR stream if exist.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop preferredHdr: ?Bool {
        get() {
            return playbackStrategyImpl.preferredHdr_
        }
        set(value) {
            playbackStrategyImpl.preferredHdr_ = value
        }
    }

    /**
     * mute the specified media stream when playing.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop mutedMediaType: ?MediaType {
        get() {
            return playbackStrategyImpl.mutedMediaType_
        }
        set(value) {
            playbackStrategyImpl.mutedMediaType_ = value
        }
    }

    /**
     * Audio language.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop preferredAudioLanguage: ?String {
        get() {
            return playbackStrategyImpl.preferredAudioLanguage_
        }
        set(value) {
            playbackStrategyImpl.preferredAudioLanguage_ = value
        }
    }

    /**
     * Subtitle language.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop preferredSubtitleLanguage: ?String {
        get() {
            return playbackStrategyImpl.preferredSubtitleLanguage_
        }
        set(value) {
            playbackStrategyImpl.preferredSubtitleLanguage_ = value
        }
    }

    /**
     * Constructs a PlaybackStrategy.
     *
     * @param { ?UInt32 } [preferredWidth] - Preferred stream width.
     * @param { ?UInt32 } [preferredHeight] - Preferred stream height.
     * @param { ?UInt32 } [preferredBufferDuration] - Preferred buffer duration.
     * @param { ?Bool } [preferredHdr] - Whether to prefer an HDR stream if exists.
     * @param { ?MediaType } [mutedMediaType] - Media type to mute during playback.
     * @param { ?String } [preferredAudioLanguage] - Preferred audio language.
     * @param { ?String } [preferredSubtitleLanguage] - Preferred subtitle language.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public init(
        preferredWidth!: ?UInt32 = None,
        preferredHeight!: ?UInt32 = None,
        preferredBufferDuration!: ?UInt32 = None,
        preferredHdr!: ?Bool = None,
        mutedMediaType!: ?MediaType = None,
        preferredAudioLanguage!: ?String = None,
        preferredSubtitleLanguage!: ?String = None
    ) {
        this.playbackStrategyImpl = PlaybackStrategyImpl()
        this.playbackStrategyImpl.preferredWidth_ = preferredWidth
        this.playbackStrategyImpl.preferredHeight_ = preferredHeight
        this.playbackStrategyImpl.preferredBufferDuration_ = preferredBufferDuration
        this.playbackStrategyImpl.preferredHdr_ = preferredHdr
        this.playbackStrategyImpl.mutedMediaType_ = mutedMediaType
        this.playbackStrategyImpl.preferredAudioLanguage_ = preferredAudioLanguage
        this.playbackStrategyImpl.preferredSubtitleLanguage_ = preferredSubtitleLanguage
    }
}

class SubtitleInfoImpl {
    var duration_: ?Int32 = None
    var startTime_: ?Int32 = None
    var text_: ?String = None
}

/**
 * Provides subtitle information. When a subtitle update event is subscribed to, the information about the
 * external subtitle is returned through a callback.
 * Can be synchronized to the time reported by AVPlayer#timeUpdate event
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class SubtitleInfo {
    private var subtitleInfoImpl: SubtitleInfoImpl = SubtitleInfoImpl()

    /**
     * Duration of the text to be displayed, as milliseconds.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop duration: ?Int32 {
        get() {
            return subtitleInfoImpl.duration_
        }
        set(value) {
            subtitleInfoImpl.duration_ = value
        }
    }

    /**
     * Display start time of the text, as milliseconds.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop startTime: ?Int32 {
        get() {
            return subtitleInfoImpl.startTime_
        }
        set(value) {
            subtitleInfoImpl.startTime_ = value
        }
    }

    /**
     * Text information of current update event.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop text: ?String {
        get() {
            return subtitleInfoImpl.text_
        }
        set(value) {
            subtitleInfoImpl.text_ = value
        }
    }
}

/**
 * Defines the type of the callback invoked to report the video size change.
 */
public type OnVideoSizeChangeHandler = Callback2Argument<Int32, Int32>

/**
 * Defines the type of the callback invoked to report the track selection change.
 */
public type OnTrackChangeHandler = Callback2Argument<Int32, Bool>

/**
 * Defines the type of the callback invoked to report the buffering update.
 */
public type OnBufferingUpdateHandler = Callback2Argument<BufferingInfoType, Int32>

/**
 * Defines the type of the callback invoked to report the AVPlayer state change.
 */
public type OnAVPlayerStateChangeHandle = Callback2Argument<AVPlayerState, StateChangeReason>

/**
 * Defines the type of the callback invoked to report the playback rate change completion.
 */
public type OnPlaybackRateDone = Callback1Argument<Float64>
