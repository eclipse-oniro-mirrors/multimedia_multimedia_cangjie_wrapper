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

// Minimal mock of the ohos.multimedia.media public surface (both the
// since-22 baseline and the 26.1.0 additions). This file is a compilation
// shim for the mingw/mac mock branch only. It provides the type and
// function signatures without any real capability and is NOT part of the
// device build.

package ohos.multimedia.media

import ohos.array_buffer.ArrayBuffer
import ohos.business_exception.{AsyncCallback, BusinessException}
import ohos.callback_invoke.{Callback0Argument, Callback1Argument, Callback2Argument, Callback3ArgumentWithReturn}
import ohos.labels.APILevel
import ohos.multimedia.audio.{AudioCapturerChangeInfo, AudioRendererInfo, AudioRendererRate,
    AudioStreamDeviceChangeInfo, InterruptEvent, InterruptMode}
import ohos.multimedia.image.PixelMap

import std.collection.HashMap
import std.deriving.Derive

@!APILevel[
    since: "22",
    syscap: "SystemCapability.Multimedia.Media.AVImageGenerator",
    throwexception: true,
    workerthread: true
]
public func createAVImageGenerator(): AVImageGenerator {
    return AVImageGenerator()
}

@!APILevel[
    since: "22",
    syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
]
public class AVImageGenerator {
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
        throwexception: true
    ]
    public mut prop fdSrc: AVFileDescriptor {

        get() {
            return AVFileDescriptor(
                0,
                offset: 0,
                length: 0
            )
        }

        set(_) {}
    }

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator",
        throwexception: true,
        workerthread: true
    ]
    public func fetchFrameByTime(timeUs: Int64, options: AVImageQueryOptions, param: PixelMapParams): PixelMap {
        return PixelMap()
    }

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator",
        throwexception: true,
        workerthread: true
    ]
    public func release(): Unit {
        return ()
    }

    public init() {
        super()
    }
}

@!APILevel[
    since: "22",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class AVFileDescriptor {
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var fd: Int32

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var offset: Int64

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var length: Int64

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public init(
        fd: Int32,
        offset!: Int64 = 0,
        length!: Int64 = -1
    ) {
        super()
        this.fd = 0
        this.offset = 0
        this.length = 0
    }
}

@!APILevel[
    since: "22",
    syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
]
public class PixelMapParams {
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    public var width: Int32

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    public var height: Int32

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    public init(width!: Int32 = -1, height!: Int32 = -1) {
        super()
        this.width = 0
        this.height = 0
    }
}

@!APILevel[
    since: "22",
    syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
]
public enum AVImageQueryOptions {
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    AvImageQueryNextSync
    |
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    AvImageQueryPreviousSync
    |
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    AvImageQueryClosestSync
    |
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    AvImageQueryClosest
    | ...
}

extend AVImageQueryOptions <: ToString {
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    public func toString(): String {
        return String()
    }
}

extend AVImageQueryOptions <: Equatable<AVImageQueryOptions> {
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    public operator func ==(other: AVImageQueryOptions): Bool {
        return true
    }

    @!APILevel[
        since: "22",
        syscap: "SystemCapability.Multimedia.Media.AVImageGenerator"
    ]
    public operator func !=(other: AVImageQueryOptions): Bool {
        return true
    }
}

// ============================================================================
// 26.1.0 additions
// ============================================================================

internal class DefaultDataSrcCallback <: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32> {
    public func invoke(_: ?BusinessException, _: ArrayBuffer, _: UInt32, _: Int64): Int32 {
        return -1
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer"
]
public class AVDataSrcDescriptor {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop fileSize: Int64 {
        get() {
            return -1
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop callback: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32> {
        get() {
            return DefaultDataSrcCallback()
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public init(
        _: Int64,
        _: Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32>
    ) {}
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum StateChangeReason {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    User
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Background
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer"
]
public enum AVPlayerState {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Idle
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Initialized
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Prepared
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Playing
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Paused
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Completed
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Stopped
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Released
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    Error
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
]
public enum VideoScaleType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
    ]
    VideoScaleTypeFit
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
    ]
    VideoScaleTypeFitCrop
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.VideoPlayer"
    ]
    VideoScaleTypeScaledAspect
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum SeekMode {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekNextSync
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekPrevSync
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekClosest
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    SeekContinuous
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum SwitchMode {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Smooth
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Segment
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Closest
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum MediaType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeUnsupported
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeAud
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeVid
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeSubtitle
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeAttachment
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeData
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeTimedMetadata
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    MediaTypeAuxiliary
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum BufferingInfoType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferingStart
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferingEnd
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferingPercent
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CachedDuration
    | ...
}

@Derive[ToString, Equatable, Hashable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum PlaybackInfoKey {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    ServerIpAddress
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AvgDownloadRate
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    DownloadRate
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    IsDownloading
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    BufferDuration
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum ValueType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    INT(Int32)
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    INT64(Int64)
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    DOUBLE(Float64)
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    STRING(String)
    | ...
}

public type MediaDescription = HashMap<String, ValueType>

public type PlaybackInfo = HashMap<PlaybackInfoKey, ValueType>

public type OnVideoSizeChangeHandler = Callback2Argument<Int32, Int32>

public type OnTrackChangeHandler = Callback2Argument<Int32, Bool>

public type OnBufferingUpdateHandler = Callback2Argument<BufferingInfoType, Int32>

public type OnAVPlayerStateChangeHandle = Callback2Argument<AVPlayerState, StateChangeReason>

public type OnPlaybackRateDone = Callback1Argument<Float64>

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class PlaybackStrategy {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var preferredWidth: ?UInt32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var preferredHeight: ?UInt32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var preferredBufferDuration: ?UInt32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var preferredHdr: ?Bool = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var mutedMediaType: ?MediaType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var preferredAudioLanguage: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var preferredSubtitleLanguage: ?String = None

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
        super()
        this.preferredWidth = preferredWidth
        this.preferredHeight = preferredHeight
        this.preferredBufferDuration = preferredBufferDuration
        this.preferredHdr = preferredHdr
        this.mutedMediaType = mutedMediaType
        this.preferredAudioLanguage = preferredAudioLanguage
        this.preferredSubtitleLanguage = preferredSubtitleLanguage
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class SubtitleInfo {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var duration: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var startTime: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var text: ?String = None
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer",
    throwexception: true
]
public func createAVPlayer(callback: AsyncCallback<AVPlayer>): Unit {
    callback(None, Some(AVPlayer()))
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer"
]
public class AVPlayer {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func prepare(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func play(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func pause(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func stop(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func reset(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func seek(timeMs: Int32, mode!: ?SeekMode = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func setVolume(volume: Float32): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func getSelectedTracks(callback: AsyncCallback<Array<Int32>>): Unit {
        callback(None, Some(Array<Int32>()))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func selectTrack(index: Int32, callback: AsyncCallback<Unit>, mode!: ?SwitchMode = None): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func deselectTrack(index: Int32, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func addSubtitleFromUrl(url: String, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func getTrackDescription(callback: AsyncCallback<Array<MediaDescription>>): Unit {
        callback(None, Some(Array<MediaDescription>()))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func getPlaybackInfo(callback: AsyncCallback<PlaybackInfo>): Unit {
        callback(None, Some(HashMap<PlaybackInfoKey, ValueType>()))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func setPlaybackStrategy(strategy: PlaybackStrategy, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func setMediaMuted(mediaType: MediaType, muted: Bool, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var url: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var fdSrc: ?AVFileDescriptor = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var dataSrc: ?AVDataSrcDescriptor = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var loop: Bool = false

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var audioInterruptMode: ?InterruptMode = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var audioRendererInfo: ?AudioRendererInfo = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop currentTime: Int32 {
        get() {
            return -1
        }
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop duration: Int32 {
        get() {
            return -1
        }
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop state: AVPlayerState {
        get() {
            return AVPlayerState.Idle
        }
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var surfaceId: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop width: Int32 {
        get() {
            return 0
        }
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop height: Int32 {
        get() {
            return 0
        }
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public var videoScaleType: ?VideoScaleType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func setBitrate(bitrate: Int32): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onVolumeChange(callback: Callback1Argument<Float32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onEndOfStream(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onSeekDone(callback: Callback1Argument<Int32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onBitrateDone(callback: Callback1Argument<Int32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onTimeUpdate(callback: Callback1Argument<Int32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onDurationUpdate(callback: Callback1Argument<Int32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onStartRenderFrame(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAudioInterrupt(callback: Callback1Argument<InterruptEvent>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAvailableBitrates(callback: Callback1Argument<Array<Int32>>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func onError(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAudioOutputDeviceChangeWithInfo(callback: Callback1Argument<AudioStreamDeviceChangeInfo>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onSubtitleUpdate(callback: Callback1Argument<SubtitleInfo>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onTrackInfoUpdate(callback: Callback1Argument<Array<MediaDescription>>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAmplitudeUpdate(callback: Callback1Argument<Array<Float32>>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onStateChange(callback: OnAVPlayerStateChangeHandle): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onVideoSizeChange(callback: OnVideoSizeChangeHandler): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onTrackChange(callback: OnTrackChangeHandler): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onBufferingUpdate(callback: OnBufferingUpdateHandler): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onPlaybackRateDone(callback: OnPlaybackRateDone): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offVolumeChange(callback!: ?Callback1Argument<Float32> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offEndOfStream(callback!: ?Callback0Argument = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offSeekDone(callback!: ?Callback1Argument<Int32> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offBitrateDone(callback!: ?Callback1Argument<Int32> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offTimeUpdate(callback!: ?Callback1Argument<Int32> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offDurationUpdate(callback!: ?Callback1Argument<Int32> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offStartRenderFrame(callback!: ?Callback0Argument = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAudioInterrupt(callback!: ?Callback1Argument<InterruptEvent> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAvailableBitrates(callback!: ?Callback1Argument<Array<Int32>> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offError(callback!: ?Callback0Argument = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAudioOutputDeviceChangeWithInfo(
        callback!: ?Callback1Argument<AudioStreamDeviceChangeInfo> = None
    ): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offSubtitleUpdate(callback!: ?Callback1Argument<SubtitleInfo> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offTrackInfoUpdate(callback!: ?Callback1Argument<Array<MediaDescription>> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAmplitudeUpdate(callback!: ?Callback1Argument<Array<Float32>> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offStateChange(callback!: ?OnAVPlayerStateChangeHandle = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offVideoSizeChange(callback!: ?OnVideoSizeChangeHandler = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offTrackChange(callback!: ?OnTrackChangeHandler = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offBufferingUpdate(callback!: ?OnBufferingUpdateHandler = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offPlaybackRateDone(callback!: ?OnPlaybackRateDone = None): Unit {
    }

    public init() {
        super()
    }
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum AVRecorderState {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Idle
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Prepared
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Started
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Paused
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Stopped
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Released
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    Error
    | ...
}

public type OnAVRecorderStateChangeHandler = Callback2Argument<AVRecorderState, StateChangeReason>

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum ContainerFormatType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftMpeg4
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftMpeg4a
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftMp3
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftWav
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftAmr
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    CftAac
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum CodecMimeType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoH263
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoAvc
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoMpeg2
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoMpeg4
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoVp8
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioAac
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioVorbis
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioFlac
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    VideoHevc
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioMp3
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioG711mu
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioAmrNb
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioAmrWb
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AudioRaw
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum AudioSourceType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeDefault
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeMic
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeVoiceRecognition
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeVoiceCommunication
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeVoiceMessage
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AudioSourceTypeCamcorder
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum VideoSourceType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    VideoSourceTypeSurfaceYuv
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    VideoSourceTypeSurfaceEs
    | ...
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public enum FileGenerationMode {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AppCreate
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    AutoCreateCameraScene
    | ...
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class EncoderInfo {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop mimeType: CodecMimeType {
        get() {
            return CodecMimeType.AudioAac
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop bitRate: ?EncoderInfoRange {
        get() {
            return None
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop frameRate: ?EncoderInfoRange {
        get() {
            return None
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop width: ?EncoderInfoRange {
        get() {
            return None
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop height: ?EncoderInfoRange {
        get() {
            return None
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop channels: ?EncoderInfoRange {
        get() {
            return None
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop sampleRate: ?Array<Int32> {
        get() {
            return None
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop encoderType: String {
        get() {
            return ""
        }
        set(_) {}
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class EncoderInfoRange {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop min: Int32 {
        get() {
            return 0
        }
        set(_) {}
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public mut prop max: Int32 {
        get() {
            return 0
        }
        set(_) {}
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class AVRecorderProfile {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var audioBitrate: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var audioChannels: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var audioCodec: ?CodecMimeType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var audioSampleRate: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var fileFormat: ContainerFormatType = ContainerFormatType.CftMpeg4

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var videoBitrate: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var videoCodec: ?CodecMimeType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var videoFrameWidth: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var videoFrameHeight: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var videoFrameRate: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var isHdr: ?Bool = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var enableTemporalScale: ?Bool = None
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class AVRecorderConfig {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var audioSourceType: ?AudioSourceType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var videoSourceType: ?VideoSourceType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var profile: AVRecorderProfile = AVRecorderProfile()

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var url: String = ""

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var fileGenerationMode: ?FileGenerationMode = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var metadata: ?AVMetadata = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public var maxDuration: ?Int32 = None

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
        super()
        this.profile = profile
        this.url = url
        this.audioSourceType = audioSourceType
        this.videoSourceType = videoSourceType
        this.fileGenerationMode = fileGenerationMode
        this.metadata = metadata
        this.maxDuration = maxDuration
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder",
    throwexception: true
]
public func createAVRecorder(callback: AsyncCallback<AVRecorder>): Unit {
    callback(None, Some(AVRecorder()))
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class AVRecorder {
    @!APILevel[
        since: "26.1.0",
        permission: "ohos.permission.MICROPHONE",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func prepare(config: AVRecorderConfig, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getAVRecorderConfig(callback: AsyncCallback<AVRecorderConfig>): Unit {
        callback(None, Some(AVRecorderConfig(AVRecorderProfile(), "")))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getInputSurface(callback: AsyncCallback<String>): Unit {
        callback(None, Some(""))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func updateRotation(rotation: Int32, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func start(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func pause(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func resume(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func stop(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func reset(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getAudioCapturerMaxAmplitude(callback: AsyncCallback<Int32>): Unit {
        callback(None, Some(0))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getAvailableEncoder(callback: AsyncCallback<Array<EncoderInfo>>): Unit {
        callback(None, Some(Array<EncoderInfo>()))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getCurrentAudioCapturerInfo(callback: AsyncCallback<AudioCapturerChangeInfo>): Unit {
        callback(None, Some(AudioCapturerChangeInfo()))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func onError(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func onStateChange(callback: OnAVRecorderStateChangeHandler): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func onAudioCapturerChange(callback: Callback1Argument<AudioCapturerChangeInfo>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func offError(callback!: ?Callback0Argument = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func offStateChange(callback!: ?OnAVRecorderStateChangeHandler = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func offAudioCapturerChange(callback!: ?Callback1Argument<AudioCapturerChangeInfo> = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public prop state: AVRecorderState {
        get() {
            return AVRecorderState.Idle
        }
    }

    public init() {
        super()
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
    throwexception: true
]
public func createAVMetadataExtractor(callback: AsyncCallback<AVMetadataExtractor>): Unit {
    callback(None, Some(AVMetadataExtractor()))
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
]
public class AVMetadataExtractor {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var fdSrc: ?AVFileDescriptor = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
        throwexception: true
    ]
    public func fetchMetadata(callback: AsyncCallback<AVMetadata>): Unit {
        callback(None, Some(AVMetadata()))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    public init() {
        super()
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
]
public class AVMetadata {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var album: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var albumArtist: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var artist: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var author: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var dateTime: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var dateTimeFormat: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var composer: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var duration: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var genre: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var hasAudio: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var hasVideo: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var mimeType: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var trackCount: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var sampleRate: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var title: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var videoHeight: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var videoWidth: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var videoOrientation: ?String = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var hdrType: ?HdrType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var location: ?Location = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public var customInfo: ?HashMap<String, String> = None
}

@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum HdrType {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AvHdrTypeNone
    |
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AvHdrTypeVivid
    | ...
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class Location {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var latitude: Float64 = 0.0

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public var longitude: Float64 = 0.0
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
    throwexception: true
]
public func createAVTranscoder(callback: AsyncCallback<AVTranscoder>): Unit {
    callback(None, Some(AVTranscoder()))
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
]
public class AVTranscoderConfig {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var audioBitrate: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var audioCodec: ?CodecMimeType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var fileFormat: ContainerFormatType = ContainerFormatType.CftMpeg4

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var videoBitrate: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var videoCodec: ?CodecMimeType = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var videoFrameWidth: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var videoFrameHeight: ?Int32 = None

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public init(
        audioBitrate!: ?Int32 = None,
        audioCodec!: ?CodecMimeType = None,
        fileFormat!: ?ContainerFormatType,
        videoBitrate!: ?Int32 = None,
        videoCodec!: ?CodecMimeType = None,
        videoFrameWidth!: ?Int32 = None,
        videoFrameHeight!: ?Int32 = None
    ) {
        super()
        this.audioBitrate = audioBitrate
        this.audioCodec = audioCodec
        match (fileFormat) {
            case Some(f) => this.fileFormat = f
            case None => ()
        }
        this.videoBitrate = videoBitrate
        this.videoCodec = videoCodec
        this.videoFrameWidth = videoFrameWidth
        this.videoFrameHeight = videoFrameHeight
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
]
public class AVTranscoder {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var fdSrc: AVFileDescriptor = AVFileDescriptor(0)

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public var fdDst: Int32 = 0

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func prepare(config: AVTranscoderConfig, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func start(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func pause(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func resume(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func cancel(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func onComplete(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func onError(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func onProgressUpdate(callback: Callback1Argument<Int32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func offComplete(callback!: ?Callback0Argument = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func offError(callback!: ?Callback0Argument = None): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func offProgressUpdate(callback!: ?Callback1Argument<Int32> = None): Unit {
    }

    public init() {
        super()
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.SoundPool"
]
public class PlayParameters {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public var leftVolume: Float32 = 1.0

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public var loop: Int32 = 0

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public var priority: Int32 = 0

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public var rightVolume: Float32 = 1.0

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public var rate: AudioRendererRate = AudioRendererRate.RenderRateNormal

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public init(
        loop!: ?Int32 = None,
        rate!: ?AudioRendererRate = None,
        leftVolume!: ?Float32 = None,
        rightVolume!: ?Float32 = None,
        priority!: ?Int32 = None
    ) {
        super()
        if (let Some(loop) <- loop) {
            this.loop = loop
        }
        if (let Some(r) <- rate) {
            this.rate = r
        }
        if (let Some(leftVolume) <- leftVolume) {
            this.leftVolume = leftVolume
        }
        if (let Some(rightVolume) <- rightVolume) {
            this.rightVolume = rightVolume
        }
        if (let Some(priority) <- priority) {
            this.priority = priority
        }
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.SoundPool"
]
public class SoundPool {
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func load(uri: String, callback: AsyncCallback<Int32>): Unit {
        callback(None, Some(0))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func load(fd: Int32, offset: Int64, length: Int64, callback: AsyncCallback<Int32>): Unit {
        callback(None, Some(0))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func play(soundID: Int32, callback: AsyncCallback<Int32>, params!: ?PlayParameters = None): Unit {
        callback(None, Some(0))
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func stop(streamID: Int32, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func setLoop(streamID: Int32, loop: Int32, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func setPriority(streamID: Int32, priority: Int32, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func setVolume(
        streamID: Int32,
        leftVolume: Float32,
        rightVolume: Float32,
        callback: AsyncCallback<Unit>
    ): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func unload(soundID: Int32, callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        callback(None, None)
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func onLoadComplete(callback: Callback1Argument<Int32>): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func onPlayFinished(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func onError(callback: Callback0Argument): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func offLoadComplete(): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func offPlayFinished(): Unit {
    }

    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func offError(): Unit {
    }

    public init() {
        super()
    }
}

@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.SoundPool",
    throwexception: true
]
public func createSoundPool(
    maxStreams: Int32,
    audioRenderInfo: AudioRendererInfo,
    callback: AsyncCallback<SoundPool>
): Unit {
    callback(None, Some(SoundPool()))
}
