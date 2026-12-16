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
import ohos.business_exception.{AsyncCallback, BusinessException}
import ohos.callback_invoke.{Callback0Argument, Callback1Argument, Callback3ArgumentWithReturn, CallbackObject}
import ohos.ffi.{CArrI32, CArrUI8, Callback0Param, Callback1Param, Callback2Param, Callback3Param,
    RemoteDataLite, SUCCESS_CODE, releaseFFIData}
import ohos.labels.APILevel
import ohos.multimedia.audio.{AudioRendererInfo, AudioStreamDeviceChangeInfo, InterruptEvent, InterruptMode,
    StreamUsage}

import std.collection.ArrayList
import std.sync.Mutex

class AVPlayerImpl <: RemoteDataLite {
    // 每类事件一组（用户回调, lambdaId）注册表，用于去重与 off 精确注销
    let volumeChangeList_ = ArrayList<(CallbackObject, Int64)>()
    let volumeChangeMutex_ = Mutex()
    let endOfStreamList_ = ArrayList<(CallbackObject, Int64)>()
    let endOfStreamMutex_ = Mutex()
    let seekDoneList_ = ArrayList<(CallbackObject, Int64)>()
    let seekDoneMutex_ = Mutex()
    let bitrateDoneList_ = ArrayList<(CallbackObject, Int64)>()
    let bitrateDoneMutex_ = Mutex()
    let timeUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let timeUpdateMutex_ = Mutex()
    let durationUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let durationUpdateMutex_ = Mutex()
    let startRenderFrameList_ = ArrayList<(CallbackObject, Int64)>()
    let startRenderFrameMutex_ = Mutex()
    let audioInterruptList_ = ArrayList<(CallbackObject, Int64)>()
    let audioInterruptMutex_ = Mutex()
    let availableBitratesList_ = ArrayList<(CallbackObject, Int64)>()
    let availableBitratesMutex_ = Mutex()
    let errorList_ = ArrayList<(CallbackObject, Int64)>()
    let errorMutex_ = Mutex()
    let audioOutputDeviceChangeList_ = ArrayList<(CallbackObject, Int64)>()
    let audioOutputDeviceChangeMutex_ = Mutex()
    let subtitleUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let subtitleUpdateMutex_ = Mutex()
    let trackInfoUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let trackInfoUpdateMutex_ = Mutex()
    let amplitudeUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let amplitudeUpdateMutex_ = Mutex()
    let stateChangeList_ = ArrayList<(CallbackObject, Int64)>()
    let stateChangeMutex_ = Mutex()
    let videoSizeChangeList_ = ArrayList<(CallbackObject, Int64)>()
    let videoSizeChangeMutex_ = Mutex()
    let trackChangeList_ = ArrayList<(CallbackObject, Int64)>()
    let trackChangeMutex_ = Mutex()
    let bufferingUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let bufferingUpdateMutex_ = Mutex()
    let playbackRateDoneList_ = ArrayList<(CallbackObject, Int64)>()
    let playbackRateDoneMutex_ = Mutex()

    // dataSrc 用户回调与 lambdaId 的缓存（get dataSrc 时回填用）
    var dataSrcCb_: ?Callback3ArgumentWithReturn<ArrayBuffer, UInt32, Int64, Int32> = None
    var dataSrcCbId_: Int64 = 0

    init(instanceId: Int64) {
        super(instanceId)
    }

    ~init() {
        releaseFFIData(myDataId)
    }

    prop id: Int64 {
        get() {
            return getID()
        }
    }
}

/**
 * Creates an AVPlayer instance. This API uses an asynchronous callback to return the result.
 *
 * > **NOTE**
 * >
 * > - You are advised to create a maximum of 16 AVPlayer instances for an application in both audio and video
 * > playback scenarios.
 * >
 * > - Applications must properly manage AVPlayer instances according to their specific needs, creating and freeing
 * > them when necessary. Holding too many AVPlayer instances can lead to high memory usage, and in some cases, the
 * > system might terminate applications to free up resources.
 *
 * @param { AsyncCallback<AVPlayer> } callback - Callback used to return the result. If the operation
 * is successful,
 *     an AVPlayer instance is returned; otherwise, **null** is returned. The instance can be used to play audio and
 *     video.
 * @throws { BusinessException } 5400101 - No memory. Return by callback.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer",
    throwexception: true
]
public func createAVPlayer(callback: AsyncCallback<AVPlayer>): Unit {
    spawn {
        var errCode: Int32 = 0
        let id = unsafe { FfiMediaCreateAVPlayer(inout errCode) }
        if (errCode != SUCCESS_CODE || id <= 0) {
            let finalCode = if (errCode != SUCCESS_CODE) {
                errCode
            } else {
                MEDIA_MEMORY_ERROR
            }
            let errorCode = codeTransform(finalCode)
            AV_PLAYER_LOG.error("AVPlayer createAVPlayer failed: ${getErrorMsg(errorCode)}")
            callback(Some(BusinessException(errorCode, getErrorMsg(errorCode))), None)
            return
        }
        callback(None, Some(AVPlayer(id)))
    }
}

/**
 * AVPlayer is a playback management class. It provides APIs to manage and play media assets. Before calling any API
 * in AVPlayer, you must use
 * createAVPlayer(callback: AsyncCallback<AVPlayer>) to create
 * an AVPlayer instance.
 *
 * When using the AVPlayer instance, you are advised to register the following callbacks to proactively obtain status
 * changes: onStateChange:
 * listens for AVPlayer state changes. onError:
 * listens for error events.
 *
 * Applications must properly manage AVPlayer instances according to their specific needs, creating and freeing them
 * when necessary. Holding too many AVPlayer instances can lead to high memory usage, and in some cases, the system
 * might terminate applications to free up resources.
 *
 * For details about the audio and video playback demo, see
 * Audio Playback and
 * Video Playback.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVPlayer"
]
public class AVPlayer {
    private var avPlayerImpl: AVPlayerImpl

    init(id: Int64) {
        this.avPlayerImpl = AVPlayerImpl(id)
    }

    /**
     * Prepares for audio and video playback. This API can be called only when the AVPlayer is in the
     * initialized state.
     * The state changes can be detected by subscribing to the
     * stateChange event. This
     * API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400106 - Unsupported format. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func prepare(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerPrepare(avPlayerImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "prepare")
        }
    }

    /**
     * Starts to play an audio and video asset. This API can be called only when the AVPlayer is in the
     * prepared, paused,
     * or completed state. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 801 - Capability not supported. Return by callback.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func play(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerPlay(avPlayerImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "play")
        }
    }

    /**
     * Pauses audio and video playback. This API can be called only when the AVPlayer is in the playing state.
     * This API
     * uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func pause(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerPause(avPlayerImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "pause")
        }
    }

    /**
     * Stops audio and video playback. This API can be called only when the AVPlayer is in the prepared,
     * playing, paused,
     * or completed state. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func stop(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerStop(avPlayerImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "stop")
        }
    }

    /**
     * Resets audio and video playback. This API can be called only when the AVPlayer is in the initialized, prepared,
     * playing, paused, completed, stopped, or error state. This API uses an asynchronous callback to return
     * the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func reset(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerReset(avPlayerImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "reset")
        }
    }

    /**
     * Releases the playback resources. This API can be called when the AVPlayer is in any state except released. This
     * API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerRelease(avPlayerImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "release")
        }
    }

    /**
     * Seeks to the specified playback position. This API can be called only when the AVPlayer is in the prepared,
     * playing, paused, or completed state. You can check whether the seek operation takes effect by subscribing
     * to the
     * onSeekDone event.
     *
     * > **NOTE**
     * >
     * > **seek** is supported in live streaming scenarios.
     *
     * @param { Int32 } timeMs - Position to seek to, in ms. The value range is
     *     0, [duration].<br>When the seek
     *     mode is SeekContinuous, you can set this parameter to **-1**
     *     to end the **SeekContinuous** mode.
     * @param { ?SeekMode } [mode] - Seek mode based on the video I frame. The default value is **SeekPrevSync**.
     *     **Set this parameter only for video playback.**
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func seek(timeMs: Int32, mode!: ?SeekMode = None): Unit {
        let modeValue = SeekMode.value(mode ?? SeekMode.SeekPrevSync)
        let errCode = unsafe { FfiMediaAVPlayerSeek(avPlayerImpl.id, timeMs, modeValue) }
        throwIfNotSuccess(errCode, "AVPlayer", "seek")
    }

    /**
     * Sets the playback volume. This API can be called only when the AVPlayer is in the prepared, playing, paused, or
     * completed state. You can check whether the volume setting takes effect by subscribing to the
     * onVolumeChange event.
     *
     * @param { Float32 } volume - Relative volume. The value ranges from 0.00 to 1.00. The value **1.00** indicates the
     *     maximum volume (100%).
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func setVolume(volume: Float32): Unit {
        unsafe { FfiMediaAVPlayerSetVolume(avPlayerImpl.id, volume) }
    }

    /**
     * Obtains the indexes of the selected audio or video tracks. This API can be called only when the AVPlayer is in
     * the prepared, playing, or paused state. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Array<Int32>> } callback - Callback used to return the index array.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func getSelectedTracks(callback: AsyncCallback<Array<Int32>>): Unit {
        spawn {
            var errCode: Int32 = 0
            let carr = unsafe { FfiMediaAVPlayerGetSelectedTracks(avPlayerImpl.id, inout errCode) }
            // 提取指针值，避免闭包捕获 @C struct 局部变量
            let head = carr.head
            let size = carr.size
            let arr = if (head.isNull()) {
                Array<Int32>()
            } else {
                Array<Int32>(size, {i => unsafe { head.read(i) }})
            }
            unsafe {
                if (!head.isNull()) {
                    LibC.free<Int32>(head)
                }
            }
            invokeAsyncCallbackData(callback, errCode, arr, "AVPlayer", "getSelectedTracks")
        }
    }

    /**
     * Selects a track when the AVPlayer plays multimedia resources with multiple audio or video tracks. This API uses
     *     an asynchronous callback to return the result.
     *
     * @param { Int32 } index - Index of the track. You can call
     *     getTrackDescription to obtain all track information
     *     MediaDescription of the current resource.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @param { ?SwitchMode } [mode] - Video track mode. The default mode is **Smooth**. This parameter takes
     *     effect only
     *     for DASH/HLS network stream video track switching.<br>HLS network stream video is supported.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func selectTrack(index: Int32, callback: AsyncCallback<Unit>, mode!: ?SwitchMode = None): Unit {
        spawn {
            let modeValue = SwitchMode.value(mode ?? SwitchMode.Smooth)
            let errCode = unsafe { FfiMediaAVPlayerSelectTrack(avPlayerImpl.id, index, modeValue) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "selectTrack")
        }
    }

    /**
     * Deselects the specified track when the AVPlayer plays multimedia resources with multiple audio or video tracks.
     * This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } index - Track index, which is obtained from
     *     MediaDescription by calling
     *     getTrackDescription.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func deselectTrack(index: Int32, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerDeselectTrack(avPlayerImpl.id, index) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "deselectTrack")
        }
    }

    /**
     * Adds an external subtitle to a video based on the URL. Currently, the external subtitle must be set after
     * **fdSrc** of the video resource is set in an AVPlayer instance. This API uses an asynchronous callback to return
     *     the result.
     *
     * @param { String } url - Address of the external subtitle file.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func addSubtitleFromUrl(url: String, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let cUrl = unsafe { LibC.mallocCString(url) }
            let errCode = unsafe { FfiMediaAVPlayerAddSubtitleFromUrl(avPlayerImpl.id, cUrl) }
            unsafe {
                if (!cUrl.isNull()) {
                    LibC.free(cUrl)
                }
            }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "addSubtitleFromUrl")
        }
    }

    /**
     * Obtains the audio and video track information. This API can be called only when the AVPlayer is in the
     * prepared, playing, or paused state. To obtain information about all audio and video tracks, this API must
     * be called after the data loading callback is triggered. This API uses an asynchronous callback to return
     * the result.
     *
     * @param { AsyncCallback<Array<MediaDescription>> } callback - Callback used to return the result. If
     *     the operation is successful, **err** is **undefined** and **data** is the MediaDescription array
     *     obtained; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func getTrackDescription(callback: AsyncCallback<Array<MediaDescription>>): Unit {
        spawn {
            var errCode: Int32 = 0
            let carr = unsafe { FfiMediaAVPlayerGetTrackDescription(avPlayerImpl.id, inout errCode) }
            let arr = carr.toMaps()
            invokeAsyncCallbackData(callback, errCode, arr, "AVPlayer", "getTrackDescription")
        }
    }

    /**
     * Obtains the playback information. This API can be called only when the AVPlayer is in the prepared, playing,
     * or paused state. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<PlaybackInfo> } callback - Callback used to return the playback
     *     information.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func getPlaybackInfo(callback: AsyncCallback<PlaybackInfo>): Unit {
        spawn {
            var errCode: Int32 = 0
            let carr = unsafe { FfiMediaAVPlayerGetPlaybackInfo(avPlayerImpl.id, inout errCode) }
            let info = carr.toPlaybackInfo()
            invokeAsyncCallbackData(callback, errCode, info, "AVPlayer", "getPlaybackInfo")
        }
    }

    /**
     * Sets a playback strategy. This API can be called only when the AVPlayer is in the initialized state. This API
     *     uses an asynchronous callback to return the result.
     *
     * @param { PlaybackStrategy } strategy - Playback strategy.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func setPlaybackStrategy(strategy: PlaybackStrategy, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let cStrategy = CPlayStrategy(strategy)
            let errCode = unsafe { FfiMediaAVPlayerSetPlaybackStrategy(avPlayerImpl.id, cStrategy) }
            cStrategy.free()
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "setPlaybackStrategy")
        }
    }

    /**
     * Mutes or unmutes the audio. This API also supports whether to display the video
     * image. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only when the AVPlayer is in the prepared, playing, paused, or completed state.
     *
     * @param { MediaType } mediaType - Media type.<br>Only **MediaTypeAud** is supported.
     * **MediaTypeVid** is supported.
     * @param { Bool } muted - Specifies whether to mute or unmute the audio. **true** to mute,
     *     **false** otherwise. Also specifies whether to disable or enable the video image.
     *     **true** to disable, false otherwise.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func setMediaMuted(mediaType: MediaType, muted: Bool, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiMediaAVPlayerSetMediaMuted(avPlayerImpl.id, MediaType.value(mediaType), muted) }
            invokeAsyncCallbackUnit(callback, errCode, "AVPlayer", "setMediaMuted")
        }
    }

    /**
     * URL of the media asset. It can be set only when the AVPlayer is in the idle state.
     *
     * Supported video formats: MP4, MPEG-TS, and MKV.
     *
     * Supported audio formats: M4A, AAC, MP3, OGG, WAV, FLAC, AMR, and APE.
     *
     * **Example of supported URLs**:
     *
     * 1. FD: fd://xx
     *
     * !
     *
     * 2. HTTP: http://xx
     * 3. HTTPS: https://xx
     * 4. HLS: http://xx or https://xx
     *
     * **NOTE**
     *
     * - To set the playback URL, you need to declare the
     * ohos.permission.INTERNET
     * permission. The related error code is
     * 201 Permission Denied.
     * - After the resource handle (FD) is transferred to an AVPlayer instance, do not use the resource handle to
     * perform other read and write operations, including but not limited to transferring this handle to
     * other AVPlayer,
     * AVMetadataExtractor, AVImageGenerator, or AVTranscoder instance. Competition occurs when multiple AVPlayers use
     * the same resource handle to read and write files at the same time, resulting in errors in obtaining data.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop url: ?String {
        get() {
            var errCode: Int32 = 0
            let cUrl = unsafe { FfiMediaAVPlayerGetUrl(avPlayerImpl.id, inout errCode) }
            let result = cStringToOpt(cUrl)
            unsafe {
                if (!cUrl.isNull()) {
                    LibC.free(cUrl)
                }
            }
            throwIfNotSuccess(errCode, "AVPlayer", "get url")
            return result
        }
        set(value) {
            let cUrl = optStringToC(value)
            var errCode: Int32 = 0
            unsafe { FfiMediaAVPlayerSetUrl(avPlayerImpl.id, cUrl, inout errCode) }
            unsafe {
                if (!cUrl.isNull()) {
                    LibC.free(cUrl)
                }
            }
            throwIfNotSuccess(errCode, "AVPlayer", "set url")
        }
    }

    /**
     * FD of the media asset. It can be set only when the AVPlayer is in the idle state.
     *
     * **Use scenario**: This property is required when media assets of an application are continuously stored in a
     * file.
     *
     * The video formats MP4, MPEG-TS, and MKV are supported.
     *
     * The audio formats M4A, AAC, MP3, OGG, WAV, FLAC, AMR, and APE are supported.
     *
     * Assume that a media file that stores continuous assets consists of the following:
     *
     * Video 1 (address offset: 0, byte length: 100)
     *
     * Video 2 (address offset: 101; byte length: 50)
     *
     * Video 3 (address offset: 151, byte length: 150)
     *
     * 1. To play video 1: AVFileDescriptor { fd = resource handle; offset = 0; length = 100; }
     * 2. To play video 2: AVFileDescriptor { fd = resource handle; offset = 101; length = 50; }
     * 3. To play video 3: AVFileDescriptor { fd = resource handle; offset = 151; length = 150; }
     *
     * To play an independent media file, use **src=fd://xx**.
     *
     * **NOTE**
     *
     * WebM is no longer supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop fdSrc: ?AVFileDescriptor {
        get() {
            var errCode: Int32 = 0
            let cFd = unsafe { FfiMediaAVPlayerGetAVFileDescriptor(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get fdSrc")
            // C++ 侧无"未设置"信号，恒返回 Some（未设置时为零值 fd=0/offset=0/length=0）
            return Some(cFd.toCJObject())
        }
        set(value) {
            match (value) {
                case Some(fd) =>
                    var errCode: Int32 = 0
                    unsafe { FfiMediaAVPlayerSetAVFileDescriptor(avPlayerImpl.id, CAVFileDescriptor(fd), inout errCode) }
                    throwIfNotSuccess(errCode, "AVPlayer", "set fdSrc")
                case None =>
                    // C++ 无 None 语义，忽略 None 赋值并记录日志
                    AV_PLAYER_LOG.error("AVPlayer set fdSrc failed: None is not supported")
            }
        }
    }

    /**
     * Descriptor of a streaming media asset. It can be set only when the AVPlayer is in the idle state.
     *
     * **Use scenario**: An application plays a file that has been downloaded from a remote source and saved locally.
     * When the application has not yet downloaded the complete audio or video resources, it can start playing the data
     * that has already been retrieved. By writing the retrieved data to a local file and simultaneously reading from
     * that file, the application can achieve the capability of playing while caching.
     *
     * The video formats MP4, MPEG-TS, and MKV are supported.
     *
     * The audio formats M4A, AAC, MP3, OGG, WAV, FLAC, AMR, and APE are supported.
     *
     * A user is obtaining an audio and video file from a remote server and wants to play the downloaded file content.
     * To implement this scenario, do as follows:
     *
     * 1. Obtain the total file size, in bytes. If the total size cannot be obtained, set **fileSize** to **-1**.
     * 2. Implement the **callback** to fill in data. If **fileSize** is **-1**, the format of **callback** is
     *     **callback(buffer, length)**, and the AVPlayer obtains data in sequence; otherwise, the format is
     *     **callback(buffer, length, pos)**, and the AVPlayer seeks and obtains data in the required positions.
     * 3. Set **AVDataSrcDescriptor {fileSize = size, callback = func}**.
     *
     * **NOTE**
     *
     * WebM is no longer supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop dataSrc: ?AVDataSrcDescriptor {
        get() {
            var errCode: Int32 = 0
            let dataSrc = unsafe { FfiMediaAVPlayerGetDataSrc(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get dataSrc")
            // 未通过本实例设置过 dataSrc 时（用户回调缺失）返回 None
            if (avPlayerImpl.dataSrcCb_.isNone() || avPlayerImpl.dataSrcCbId_ != dataSrc.callback) {
                return None<AVDataSrcDescriptor>
            }
            return Some(AVDataSrcDescriptor(dataSrc.fileSize, avPlayerImpl.dataSrcCb_.getOrThrow()))
        }
        set(value) {
            match (value) {
                case Some(descriptor) =>
                    unsafe {
                        let wrapper = {
                            buffer: CArrUI8, length: UInt32, pos: Int64 =>
                            // CArrUI8 是 C++ 播放引擎的 AVSharedMemory（引擎持有，仓颉只填充）。
                            // 经 protected 构造将 Array<UInt8> 零拷贝包成 ArrayBuffer 投递（ohos.*
                            // 同模块内部通道，对应 ArkTS 的 napi_create_external_arraybuffer），
                            // 用户回调经类型化数组视图原地写，getRawData 读回后回填 C 内存。
                            let arr = Array<UInt8>(Int64(length), repeat: 0)
                            let dataSrcBuffer = ArrayBuffer(arr)
                            let res = descriptor.callback.invoke(None, dataSrcBuffer, length, pos)
                            let data = dataSrcBuffer.getRawData()
                            for (i in 0..length) {
                                buffer.head.write(Int64(i), data[Int64(i)])
                            }
                            res
                        }
                        let lambdaData = Callback3Param<CArrUI8, UInt32, Int64, Int32>(wrapper)
                        var errCode: Int32 = 0
                        FfiMediaAVPlayerSetDataSrc(avPlayerImpl.id,
                            CAVDataSrcDescriptor(descriptor.fileSize, lambdaData.getID()), inout errCode)
                        throwIfNotSuccess(errCode, "AVPlayer", "set dataSrc")
                        avPlayerImpl.dataSrcCb_ = descriptor.callback
                        avPlayerImpl.dataSrcCbId_ = lambdaData.getID()
                    }
                case None =>
                    AV_PLAYER_LOG.error("AVPlayer set dataSrc failed: None is not supported")
            }
        }
    }

    /**
     * Whether to loop playback. **true** to loop, **false** otherwise. The default value is **false**. It is
     * a dynamic
     * property
     *
     * and can be set only when the AVPlayer is in the prepared, playing, paused, or completed state.
     *
     * This setting is not supported in live mode.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop loop: Bool {
        get() {
            var errCode: Int32 = 0
            let result = unsafe { FfiMediaAVPlayerGetLoop(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get loop")
            return result
        }
        set(value) {
            var errCode: Int32 = 0
            unsafe { FfiMediaAVPlayerSetLoop(avPlayerImpl.id, value, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "set loop")
        }
    }

    /**
     * Audio interruption mode. The default value is **ShareMode**. It is a dynamic property
     *
     * and can be set only when the AVPlayer is in the prepared, playing, paused, or completed state.
     *
     * To take effect, this property must be set before play() is called for the first time.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop audioInterruptMode: ?InterruptMode {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiMediaAVPlayerGetAudioInterruptMode(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get audioInterruptMode")
            return Some(InterruptMode.parse(value))
        }
        set(value) {
            match (value) {
                case Some(mode) =>
                    var errCode: Int32 = 0
                    unsafe { FfiMediaAVPlayerSetAudioInterruptMode(avPlayerImpl.id, mode.getValue(), inout errCode) }
                    throwIfNotSuccess(errCode, "AVPlayer", "set audioInterruptMode")
                case None =>
                    AV_PLAYER_LOG.error("AVPlayer set audioInterruptMode failed: None is not supported")
            }
        }
    }

    /**
     * Audio renderer information. If the media source contains videos, the default value of **usage** is
     * **StreamUsageMovie**. Otherwise, the default value of **usage** is **StreamUsageMusic**. The default value
     * of **rendererFlags** is 0. If the default value of **usage** does not meet the requirements, configure
     * AudioRendererInfo.
     *
     * This parameter can be set only when the AVPlayer is in the initialized state.
     *
     * To take effect, this property must be set before prepare() is called for the first time.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop audioRendererInfo: ?AudioRendererInfo {
        get() {
            var errCode: Int32 = 0
            let cInfo = unsafe { FfiMediaAVPlayerGetAudioRendererInfo(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get audioRendererInfo")
            return Some(AudioRendererInfo(StreamUsage.parse(cInfo.usage), cInfo.rendererFlags))
        }
        set(value) {
            match (value) {
                case Some(info) =>
                    var errCode: Int32 = 0
                    unsafe {
                        FfiMediaAVPlayerSetAudioRendererInfo(avPlayerImpl.id,
                            CAudioRendererInfo(info.usage.getValue(), info.rendererFlags), inout errCode)
                    }
                    throwIfNotSuccess(errCode, "AVPlayer", "set audioRendererInfo")
                case None =>
                    AV_PLAYER_LOG.error("AVPlayer set audioRendererInfo failed: None is not supported")
            }
        }
    }

    /**
     * Current video playback position, in ms. It can be used as a query parameter when the AVPlayer is in
     * the prepared,
     * playing, paused, or completed state.
     *
     * The value **-1** indicates an invalid value.
     *
     * In live mode, **-1** is returned by default.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop currentTime: Int32 {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiMediaAVPlayerGetCurrentTime(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get currentTime")
            return value
        }
    }

    /**
     * Video duration, in ms. It can be used as a query parameter when the AVPlayer is in the prepared,
     * playing, paused,
     * or completed state.
     *
     * The value **-1** indicates an invalid value.
     *
     * In live mode, **-1** is returned by default.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop duration: Int32 {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiMediaAVPlayerGetDuration(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get duration")
            return value
        }
    }

    /**
     * AVPlayer state. It can be used as a query parameter when the AVPlayer is in any state.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop state: AVPlayerState {
        get() {
            var errCode: Int32 = 0
            let cState = unsafe { FfiMediaAVPlayerGetState(avPlayerImpl.id, inout errCode) }
            let stateStr = if (cState.isNull()) {
                ""
            } else {
                cState.toString()
            }
            unsafe {
                if (!cState.isNull()) {
                    LibC.free(cState)
                }
            }
            throwIfNotSuccess(errCode, "AVPlayer", "get state")
            return AVPlayerState.parse(stateStr)
        }
    }

    /**
     * Video window ID. By default, there is no video window.
     *
     * This property can be set for the first time only when the AVPlayer is in the initialized state.
     *
     * It can be updated when the AVPlayer is in the prepared, playing, paused, completed, or stopped state. After the
     * reset, the video is played in the new window.
     *
     * **Use scenario**: It is used to render the window for video playback (not involved in audio-only playback
     * scenarios).
     *
     * Create a surface ID through XComponent.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop surfaceId: ?String {
        get() {
            var errCode: Int32 = 0
            let cSurfaceId = unsafe { FfiMediaAVPlayerGetSurfaceID(avPlayerImpl.id, inout errCode) }
            let result = cStringToOpt(cSurfaceId)
            unsafe {
                if (!cSurfaceId.isNull()) {
                    LibC.free(cSurfaceId)
                }
            }
            throwIfNotSuccess(errCode, "AVPlayer", "get surfaceId")
            return result
        }
        set(value) {
            let cSurfaceId = optStringToC(value)
            var errCode: Int32 = 0
            unsafe { FfiMediaAVPlayerSetSurfaceID(avPlayerImpl.id, cSurfaceId, inout errCode) }
            unsafe {
                if (!cSurfaceId.isNull()) {
                    LibC.free(cSurfaceId)
                }
            }
            throwIfNotSuccess(errCode, "AVPlayer", "set surfaceId")
        }
    }

    /**
     * Video width, in px. It can be used as a query parameter when the AVPlayer is in the prepared, playing,
     * paused, or
     * completed state.
     *
     * The value **0** indicates an invalid value.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop width: Int32 {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiMediaAVPlayerGetWidth(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get width")
            return value
        }
    }

    /**
     * Video height, in px. It can be used as a query parameter when the AVPlayer is in the prepared, playing, paused,
     * or completed state.
     *
     * The value **0** indicates an invalid value.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public prop height: Int32 {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiMediaAVPlayerGetHeight(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get height")
            return value
        }
    }

    /**
     * Video scale type. The default value is **VideoScaleTypeFit**. It is a dynamic property
     *
     * and can be set only when the AVPlayer is in the prepared, playing, paused, or completed state.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public mut prop videoScaleType: ?VideoScaleType {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiMediaAVPlayerGetVideoScaleType(avPlayerImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVPlayer", "get videoScaleType")
            return Some(VideoScaleType.parse(value))
        }
        set(value) {
            match (value) {
                case Some(t) =>
                    var errCode: Int32 = 0
                    unsafe { FfiMediaAVPlayerSetVideoScaleType(avPlayerImpl.id, VideoScaleType.value(t), inout errCode) }
                    throwIfNotSuccess(errCode, "AVPlayer", "set videoScaleType")
                case None =>
                    AV_PLAYER_LOG.error("AVPlayer set videoScaleType failed: None is not supported")
            }
        }
    }

    /**
     * Sets the bitrate for the streaming media. This API is valid only for HLS/DASH streams. By default, the AVPlayer
     * selects a proper bitrate based on the network connection speed. This API can be called only when the
     * AVPlayer is
     * in the prepared, playing, paused, or completed state. You can check whether the setting takes effect by
     * subscribing to the bitrateDone event.
     *
     * @param { Int32 } bitrate - Bitrate to set. You can obtain the available bitrates of the current HLS/DASH
     * stream by
     *     subscribing to the
     *     availableBitrates
     *     event. If the bitrate to set is not in the list of the available bitrates, the AVPlayer selects from
     * the list
     *     the bitrate that is closed to the bitrate to set. If the length of the available bitrate list obtained
     *     through the event is 0, no bitrate can be set and the **bitrateDone** callback will not be triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func setBitrate(bitrate: Int32): Unit {
        unsafe { FfiMediaAVPlayerSetBitrate(avPlayerImpl.id, bitrate) }
    }

    /**
     * Subscribes to the event to check whether the volume is successfully set.
     *
     * @param { Callback1Argument<Float32> } callback - Callback invoked when the event is triggered.
     *     It reports the effective volume.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onVolumeChange(callback: Callback1Argument<Float32>): Unit {
        synchronized(avPlayerImpl.volumeChangeMutex_) {
            if (findCallbackObject(avPlayerImpl.volumeChangeList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onVolumeChange failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {value: Float32 => callback.invoke(None, value)}
                let lambdaData = Callback1Param<Float32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnVolumeChange(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onVolumeChange")
                replaceMediaCallback(avPlayerImpl.volumeChangeList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the event that indicates the end of the stream being played. If #loop = true is set,
     * the AVPlayer seeks to the beginning of the stream and plays the stream again. If loop is not set,
     * the completed state is reported through the #stateChange event.
     *
     * @param { Callback0Argument } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onEndOfStream(callback: Callback0Argument): Unit {
        synchronized(avPlayerImpl.endOfStreamMutex_) {
            if (findCallbackObject(avPlayerImpl.endOfStreamList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onEndOfStream failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = { => callback.invoke(None)}
                let lambdaData = Callback0Param<Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnEndOfStream(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onEndOfStream")
                replaceMediaCallback(avPlayerImpl.endOfStreamList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the event to check whether the seek operation takes effect.
     *
     * @param { Callback1Argument<Int32> } callback - Callback invoked when the event is triggered.
     *     It reports the time position requested by the user.
     *     For video playback, #SeekMode may cause the actual position to be different from that
     *     requested by the user.The exact position can be obtained from the currentTime attribute. The time
     *     in this callback only means that the requested seek operation is complete.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onSeekDone(callback: Callback1Argument<Int32>): Unit {
        synchronized(avPlayerImpl.seekDoneMutex_) {
            if (findCallbackObject(avPlayerImpl.seekDoneList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onSeekDone failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {value: Int32 => callback.invoke(None, value)}
                let lambdaData = Callback1Param<Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnSeekDone(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onSeekDone")
                replaceMediaCallback(avPlayerImpl.seekDoneList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the event to check whether the bit rate is successfully set.
     *
     * @param { Callback1Argument<Int32> } callback - Callback invoked when the event is triggered.
     *     It reports the effective bit rate.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onBitrateDone(callback: Callback1Argument<Int32>): Unit {
        synchronized(avPlayerImpl.bitrateDoneMutex_) {
            if (findCallbackObject(avPlayerImpl.bitrateDoneList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onBitrateDone failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {value: Int32 => callback.invoke(None, value)}
                let lambdaData = Callback1Param<Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnBitRateDone(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onBitrateDone")
                replaceMediaCallback(avPlayerImpl.bitrateDoneList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to playback position changes. It is used to refresh the current position of the progress bar.
     * By default, this event is reported every 100 ms. However, it is reported immediately upon
     * a successful seek operation.
     *
     * @param { Callback1Argument<Int32> } callback - Callback used to return the current time.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onTimeUpdate(callback: Callback1Argument<Int32>): Unit {
        synchronized(avPlayerImpl.timeUpdateMutex_) {
            if (findCallbackObject(avPlayerImpl.timeUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onTimeUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {value: Int32 => callback.invoke(None, value)}
                let lambdaData = Callback1Param<Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnTimeUpdate(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onTimeUpdate")
                replaceMediaCallback(avPlayerImpl.timeUpdateList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to media asset duration changes. It is used to refresh the length of the progress bar. By
     * default, this event is reported once in the prepared state. However, it can be repeatedly reported for
     * special streams that trigger duration changes. The **'durationUpdate'** event is not supported in live mode.
     *
     * @param { Callback1Argument<Int32> } callback - Callback used to return the resource duration.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onDurationUpdate(callback: Callback1Argument<Int32>): Unit {
        synchronized(avPlayerImpl.durationUpdateMutex_) {
            if (findCallbackObject(avPlayerImpl.durationUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onDurationUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {value: Int32 => callback.invoke(None, value)}
                let lambdaData = Callback1Param<Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnDurationUpdate(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onDurationUpdate")
                replaceMediaCallback(avPlayerImpl.durationUpdateList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the event that indicates rendering starts for the first frame. This subscription is
     * supported only in video playback scenarios. This event only means that the playback service sends
     * the first frame to the display module. The actual rendering effect depends on the rendering performance
     * of the display service.
     *
     * @param { Callback0Argument } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onStartRenderFrame(callback: Callback0Argument): Unit {
        synchronized(avPlayerImpl.startRenderFrameMutex_) {
            if (findCallbackObject(avPlayerImpl.startRenderFrameList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onStartRenderFrame failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = { => callback.invoke(None)}
                let lambdaData = Callback0Param<Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnStartRenderFrame(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onStartRenderFrame")
                replaceMediaCallback(avPlayerImpl.startRenderFrameList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the audio interruption event. When multiple audio and video assets are played at the same
     * time, this event is triggered based on the audio interruption mode #InterruptMode. The application needs to
     * perform corresponding processing based on different audio interruption events.
     *
     * @param { Callback1Argument<InterruptEvent> } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAudioInterrupt(callback: Callback1Argument<InterruptEvent>): Unit {
        synchronized(avPlayerImpl.audioInterruptMutex_) {
            if (findCallbackObject(avPlayerImpl.audioInterruptList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onAudioInterrupt failed: The callback is already registered")
                return
            }
            unsafe {
                // CFFI 回调送达三个原始 Int32，直接经 protected 构造 audio.InterruptEvent 后投递
                let wrapper = {eventType: Int32, forceType: Int32, hintType: Int32 =>
                    AV_PLAYER_LOG.info("onAudioInterrupt: eventType=${eventType}, forceType=${forceType}, hintType=${hintType}")
                    callback.invoke(None, InterruptEvent(eventType, forceType, hintType))}
                let lambdaData = Callback3Param<Int32, Int32, Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnAudioInterrupt(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onAudioInterrupt")
                replaceMediaCallback(avPlayerImpl.audioInterruptList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Register listens for available bitrate list collect completed events for HLS protocol stream playback.
     * This event will be reported after the #prepare called.
     *
     * @param { Callback1Argument<Array<Int32>> } callback - Callback used to listen for the playback event return
     *     available bitrate list. It returns an array that holds the available bit rates.
     *     If the array length is 0, no bit rate can be set.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAvailableBitrates(callback: Callback1Argument<Array<Int32>>): Unit {
        synchronized(avPlayerImpl.availableBitratesMutex_) {
            if (findCallbackObject(avPlayerImpl.availableBitratesList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onAvailableBitrates failed: The callback is already registered")
                return
            }
            unsafe {
                // C++ 适配层在调用后 free(carr.head)，此处只读转换；先提取指针值避免闭包捕获 @C struct 局部变量
                let wrapper = {carr: CArrI32 =>
                    let head = carr.head
                    let size = carr.size
                    let arr = if (head.isNull()) {
                        Array<Int32>()
                    } else {
                        Array<Int32>(size, {i => unsafe { head.read(i) }})
                    }
                    callback.invoke(None, arr)}
                let lambdaData = Callback1Param<CArrI32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnAvailableBitrates(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onAvailableBitrates")
                replaceMediaCallback(avPlayerImpl.availableBitratesList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Register listens for playback error events.
     *
     * @param { Callback0Argument } callback - Callback used to listen for the playback error event.
     * @throws { BusinessException } 201 - Permission denied.
     * @throws { BusinessException } 801 - Capability not supported.
     * @throws { BusinessException } 5400101 - No memory.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400104 - Time out.
     * @throws { BusinessException } 5400105 - Service died.
     * @throws { BusinessException } 5400106 - Unsupported format.
     * @throws { BusinessException } 5410002 - Seek continuous unsupported.
     * @throws { BusinessException } 5411001 - IO can not find host.
     * @throws { BusinessException } 5411002 - IO connection timeout.
     * @throws { BusinessException } 5411003 - IO network abnormal.
     * @throws { BusinessException } 5411004 - IO network unavailable.
     * @throws { BusinessException } 5411005 - IO no permission.
     * @throws { BusinessException } 5411006 - IO request denied.
     * @throws { BusinessException } 5411007 - IO resource not found.
     * @throws { BusinessException } 5411008 - IO SSL client cert needed.
     * @throws { BusinessException } 5411009 - IO SSL connect fail.
     * @throws { BusinessException } 5411010 - IO SSL server cert untrusted.
     * @throws { BusinessException } 5411011 - IO unsupported request.
     * @throws { BusinessException } 5411012 - Http cleartext traffic is not permitted.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer",
        throwexception: true
    ]
    public func onError(callback: Callback0Argument): Unit {
        synchronized(avPlayerImpl.errorMutex_) {
            if (findCallbackObject(avPlayerImpl.errorList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onError failed: The callback is already registered")
                return
            }
            unsafe {
                // onError 契约（.cj.d @throws 5400101~5411012）要求错误码随事件上报：
                // C++ 传入的 errorCode 已是 ExtAPI9 口径（如 5400102/5400106），errorMsg 为 native 明细
                let wrapper = {errorCode: Int32, errorMsg: CString =>
                    AV_PLAYER_LOG.error("AVPlayer onError: ${errorCode}, ${errorMsg.toString()}")
                    callback.invoke(Some(BusinessException(errorCode, errorMsg.toString())))}
                let lambdaData = Callback2Param<Int32, CString, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnError(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onError")
                replaceMediaCallback(avPlayerImpl.errorList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to audio stream output device changes and reasons. This API uses an asynchronous callback to
     * return the result.
     *
     * When subscribing to this event, you are advised to implement the player behavior when the device is
     * connected or disconnected by referring to Handling Output Device Changes Gracefully.
     *
     * @param { Callback1Argument<AudioStreamDeviceChangeInfo> } callback - Callback used to return the output device
     *     descriptor of the current audio stream and the change reason.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAudioOutputDeviceChangeWithInfo(callback: Callback1Argument<AudioStreamDeviceChangeInfo>): Unit {
        synchronized(avPlayerImpl.audioOutputDeviceChangeMutex_) {
            if (findCallbackObject(avPlayerImpl.audioOutputDeviceChangeList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onAudioOutputDeviceChangeWithInfo failed: The callback is already registered")
                return
            }
            unsafe {
                // C++ 适配层在调用后 FreeCArrDeviceDescriptor，此处只读转换后投递
                let wrapper = {info: CAudioStreamDeviceChangeInfo =>
                    callback.invoke(None, cAudioStreamDeviceChangeInfoToAudio(info))}
                let lambdaData = Callback1Param<CAudioStreamDeviceChangeInfo, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnAudioDeviceChange(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onAudioOutputDeviceChangeWithInfo")
                replaceMediaCallback(avPlayerImpl.audioOutputDeviceChangeList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to subtitle update events. When external subtitles exist, the system notifies the application
     * through the subscribed-to callback. An application can subscribe to only one subtitle update event. When
     * the application initiates multiple subscriptions to this event, the last subscription is applied.
     * The event is triggered when the external subtitle is updated.
     *
     * @param { Callback1Argument<SubtitleInfo> } callback - Callback invoked when the subtitle is updated.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onSubtitleUpdate(callback: Callback1Argument<SubtitleInfo>): Unit {
        synchronized(avPlayerImpl.subtitleUpdateMutex_) {
            if (findCallbackObject(avPlayerImpl.subtitleUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onSubtitleUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                // C++ 适配层在调用后 free(info.text)，toSubtitleInfo 为只读转换
                let wrapper = {info: CSubtitleInfo => callback.invoke(None, info.toSubtitleInfo())}
                let lambdaData = Callback1Param<CSubtitleInfo, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnSubtitleUpdate(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onSubtitleUpdate")
                replaceMediaCallback(avPlayerImpl.subtitleUpdateList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to track information update events. When the track information is updated, the system notifies
     * the application through the subscribed-to callback. An application can subscribe to only one track change
     * event. When the application initiates multiple subscriptions to this event, the last subscription is
     * applied.
     *
     * @param { Callback1Argument<Array<MediaDescription>> } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onTrackInfoUpdate(callback: Callback1Argument<Array<MediaDescription>>): Unit {
        synchronized(avPlayerImpl.trackInfoUpdateMutex_) {
            if (findCallbackObject(avPlayerImpl.trackInfoUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onTrackInfoUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                // C++ 适配层在调用后 FreeCArrCMediaDescription，toMapsRead 为只读转换
                let wrapper = {carr: CArrCMediaDescription => callback.invoke(None, carr.toMapsRead())}
                let lambdaData = Callback1Param<CArrCMediaDescription, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnTrackInfoUpdate(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onTrackInfoUpdate")
                replaceMediaCallback(avPlayerImpl.trackInfoUpdateList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to update events of the maximum audio level value, which is periodically reported when audio
     * resources are played.
     * The event is triggered when the amplitude changes.
     *
     * @param { Callback1Argument<Array<Float32>> } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onAmplitudeUpdate(callback: Callback1Argument<Array<Float32>>): Unit {
        synchronized(avPlayerImpl.amplitudeUpdateMutex_) {
            if (findCallbackObject(avPlayerImpl.amplitudeUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onAmplitudeUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                // C++ 适配层在调用后 free(vec.head)，此处只读转换
                let wrapper = {carr: CArrCFloat => callback.invoke(None, carr.toFloatArray())}
                let lambdaData = Callback1Param<CArrCFloat, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnAmplitudeUpdate(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onAmplitudeUpdate")
                replaceMediaCallback(avPlayerImpl.amplitudeUpdateList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the AVPlayer state change event. The event is triggered when the AVPlayer switches from the
     * current state to the target state.
     *
     * @param { OnAVPlayerStateChangeHandle } callback - Callback invoked when the event is triggered. The callback receives the new state and the reason for the state change.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onStateChange(callback: OnAVPlayerStateChangeHandle): Unit {
        synchronized(avPlayerImpl.stateChangeMutex_) {
            if (findCallbackObject(avPlayerImpl.stateChangeList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onStateChange failed: The callback is already registered")
                return
            }
            unsafe {
                // C++ 适配层在调用后 free(cstr)，此处只读
                let wrapper = {stateStr: CString, reason: Int32 =>
                    callback.invoke(None, AVPlayerState.parse(stateStr.toString()), StateChangeReason.parse(reason))}
                let lambdaData = Callback2Param<CString, Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnStateChange(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onStateChange")
                replaceMediaCallback(avPlayerImpl.stateChangeList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the video size change event. The event is triggered when the video width and height change.
     *
     * @param { OnVideoSizeChangeHandler } callback - Callback invoked when the event is triggered. The callback receives the video width and height.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onVideoSizeChange(callback: OnVideoSizeChangeHandler): Unit {
        synchronized(avPlayerImpl.videoSizeChangeMutex_) {
            if (findCallbackObject(avPlayerImpl.videoSizeChangeList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onVideoSizeChange failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {width: Int32, height: Int32 => callback.invoke(None, width, height)}
                let lambdaData = Callback2Param<Int32, Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnVideoSizeChange(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onVideoSizeChange")
                replaceMediaCallback(avPlayerImpl.videoSizeChangeList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the track selection change event. The event is triggered when a track is selected or deselected.
     *
     * @param { OnTrackChangeHandler } callback - Callback invoked when the event is triggered. The callback receives the track index and whether the track is selected.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onTrackChange(callback: OnTrackChangeHandler): Unit {
        synchronized(avPlayerImpl.trackChangeMutex_) {
            if (findCallbackObject(avPlayerImpl.trackChangeList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onTrackChange failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {index: Int32, isSelect: Bool => callback.invoke(None, index, isSelect)}
                let lambdaData = Callback2Param<Int32, Bool, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnTrackChange(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onTrackChange")
                replaceMediaCallback(avPlayerImpl.trackChangeList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the buffering update event. The event is triggered when the buffering status of the network stream changes.
     *
     * @param { OnBufferingUpdateHandler } callback - Callback invoked when the event is triggered. The callback receives the buffering info type and the corresponding value.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onBufferingUpdate(callback: OnBufferingUpdateHandler): Unit {
        synchronized(avPlayerImpl.bufferingUpdateMutex_) {
            if (findCallbackObject(avPlayerImpl.bufferingUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onBufferingUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {infoType: Int32, value: Int32 =>
                    callback.invoke(None, BufferingInfoType.parse(infoType), value)}
                let lambdaData = Callback2Param<Int32, Int32, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnBufferingUpdate(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onBufferingUpdate")
                replaceMediaCallback(avPlayerImpl.bufferingUpdateList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to the playback rate change completion event. The event is triggered when the playback rate setting is complete.
     *
     * @param { OnPlaybackRateDone } callback - Callback invoked when the event is triggered. The callback receives the playback rate that has been set.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func onPlaybackRateDone(callback: OnPlaybackRateDone): Unit {
        synchronized(avPlayerImpl.playbackRateDoneMutex_) {
            if (findCallbackObject(avPlayerImpl.playbackRateDoneList_, callback)) {
                AV_PLAYER_LOG.error("AVPlayer onPlaybackRateDone failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {speedRate: Float64 => callback.invoke(None, speedRate)}
                let lambdaData = Callback1Param<Float64, Unit>(wrapper)
                let errCode = FfiMediaAVPlayerOnPlaybackRateDone(avPlayerImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVPlayer", "onPlaybackRateDone")
                replaceMediaCallback(avPlayerImpl.playbackRateDoneList_, callback, lambdaData.getID())
            }
        }
    }

    /**
     * Unsubscribes from the event that checks whether the volume is successfully set.
     *
     * @param { ?Callback1Argument<Float32> } [callback] - Callback invoked when the event is triggered.
     *     It reports the effective volume.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **volumeChange** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offVolumeChange(callback!: ?Callback1Argument<Float32> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.volumeChangeList_, avPlayerImpl.volumeChangeMutex_, cb,
                FfiMediaAVPlayerOffVolumeChange, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.volumeChangeList_, avPlayerImpl.volumeChangeMutex_,
                FfiMediaAVPlayerOffVolumeChangeAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unregister listens for media playback endOfStream event.
     *
     * @param { ?Callback0Argument } [callback] - Callback used to listen for the playback end of stream.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **endOfStream** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offEndOfStream(callback!: ?Callback0Argument = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.endOfStreamList_, avPlayerImpl.endOfStreamMutex_, cb,
                FfiMediaAVPlayerOffEndOfStream, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.endOfStreamList_, avPlayerImpl.endOfStreamMutex_,
                FfiMediaAVPlayerOffEndOfStreamAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the event that checks whether the seek operation takes effect.
     *
     * @param { ?Callback1Argument<Int32> } [callback] - Callback invoked when the event is triggered.
     *     It reports the time position requested by the user.
     *     For video playback, SeekMode may cause the actual position to be different from that requested by the user.
     *     The exact position can be obtained from the currentTime attribute. The time in this callback
     *     only means that the requested seek operation is complete.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **seekDone** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offSeekDone(callback!: ?Callback1Argument<Int32> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.seekDoneList_, avPlayerImpl.seekDoneMutex_, cb,
                FfiMediaAVPlayerOffSeekDone, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.seekDoneList_, avPlayerImpl.seekDoneMutex_,
                FfiMediaAVPlayerOffSeekDoneAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the event that checks whether the bit rate is successfully set.
     *
     * @param { ?Callback1Argument<Int32> } [callback] - Callback invoked when the event is triggered.
     *     It reports the effective bit rate.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **bitrateDone** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offBitrateDone(callback!: ?Callback1Argument<Int32> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.bitrateDoneList_, avPlayerImpl.bitrateDoneMutex_, cb,
                FfiMediaAVPlayerOffBitRateDone, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.bitrateDoneList_, avPlayerImpl.bitrateDoneMutex_,
                FfiMediaAVPlayerOffBitRateDoneAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from playback position changes.
     *
     * @param { ?Callback1Argument<Int32> } [callback] - Callback used to return the current time.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **timeUpdate** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offTimeUpdate(callback!: ?Callback1Argument<Int32> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.timeUpdateList_, avPlayerImpl.timeUpdateMutex_, cb,
                FfiMediaAVPlayerOffTimeUpdate, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.timeUpdateList_, avPlayerImpl.timeUpdateMutex_,
                FfiMediaAVPlayerOffTimeUpdateAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from media asset duration changes.
     *
     * @param { ?Callback1Argument<Int32> } [callback] - Callback used to return the resource duration.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **durationUpdate** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offDurationUpdate(callback!: ?Callback1Argument<Int32> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.durationUpdateList_, avPlayerImpl.durationUpdateMutex_, cb,
                FfiMediaAVPlayerOffDurationUpdate, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.durationUpdateList_, avPlayerImpl.durationUpdateMutex_,
                FfiMediaAVPlayerOffDurationUpdateAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unregister listens for start render video frame events.
     *
     * @param { ?Callback0Argument } [callback] - Callback used to listen for the playback event return .
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **startRenderFrame** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offStartRenderFrame(callback!: ?Callback0Argument = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.startRenderFrameList_, avPlayerImpl.startRenderFrameMutex_,
                cb, FfiMediaAVPlayerOffStartRenderFrame, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.startRenderFrameList_, avPlayerImpl.startRenderFrameMutex_,
                FfiMediaAVPlayerOffStartRenderFrameAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the audio interruption event.
     *
     * @param { ?Callback1Argument<InterruptEvent> } [callback] - Callback invoked when the event is triggered. If this
     *     parameter is specified, only the specified callback is unregistered. Otherwise, all callbacks
     *     associated with the **audioInterrupt** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAudioInterrupt(callback!: ?Callback1Argument<InterruptEvent> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.audioInterruptList_, avPlayerImpl.audioInterruptMutex_, cb,
                FfiMediaAVPlayerOffAudioInterrupt, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.audioInterruptList_, avPlayerImpl.audioInterruptMutex_,
                FfiMediaAVPlayerOffAudioInterruptAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unregister listens for available bitrate list collect completed events for HLS protocol stream playback.
     * This event will be reported after the #prepare called.
     *
     * @param { ?Callback1Argument<Array<Int32>> } [callback] - Callback used to listen for the playback
     *     event return available bitrate list.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **availableBitrates** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAvailableBitrates(callback!: ?Callback1Argument<Array<Int32>> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.availableBitratesList_, avPlayerImpl.availableBitratesMutex_,
                cb, FfiMediaAVPlayerOffAvailableBitrates, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.availableBitratesList_, avPlayerImpl.availableBitratesMutex_,
                FfiMediaAVPlayerOffAvailableBitratesAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from AVPlayer errors.
     *
     * @param { ?Callback0Argument } [callback] - Callback used to return the error code ID and
     * error message.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **error** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offError(callback!: ?Callback0Argument = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.errorList_, avPlayerImpl.errorMutex_, cb,
                FfiMediaAVPlayerOffError, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.errorList_, avPlayerImpl.errorMutex_,
                FfiMediaAVPlayerOffErrorAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from audio stream output device changes and reasons. This API uses an asynchronous callback
     * to return the result.
     *
     * @param { ?Callback1Argument<AudioStreamDeviceChangeInfo> } [callback] - Callback used to return the output device
     *     descriptor of the current audio stream and the change reason. If this parameter is specified, only
     *     the specified callback is unregistered. Otherwise, all callbacks associated with the
     *     **audioOutputDeviceChangeWithInfo** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAudioOutputDeviceChangeWithInfo(
        callback!: ?Callback1Argument<AudioStreamDeviceChangeInfo> = None
    ): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.audioOutputDeviceChangeList_,
                avPlayerImpl.audioOutputDeviceChangeMutex_, cb, FfiMediaAVPlayerOffAudioDeviceChange,
                avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.audioOutputDeviceChangeList_,
                avPlayerImpl.audioOutputDeviceChangeMutex_, FfiMediaAVPlayerOffAudioDeviceChangeAll,
                avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from subtitle update events.
     *
     * @param { ?Callback1Argument<SubtitleInfo> } [callback] - Callback that has been registered to listen for subtitle
     *     update events. If this parameter is specified, only the specified callback is unregistered. Otherwise,
     *     all callbacks associated with the **subtitleUpdate** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offSubtitleUpdate(callback!: ?Callback1Argument<SubtitleInfo> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.subtitleUpdateList_, avPlayerImpl.subtitleUpdateMutex_, cb,
                FfiMediaAVPlayerOffSubtitleUpdate, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.subtitleUpdateList_, avPlayerImpl.subtitleUpdateMutex_,
                FfiMediaAVPlayerOffSubtitleUpdateAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from track information update events.
     *
     * @param { ?Callback1Argument<Array<MediaDescription>> } [callback] - Callback that has been registered to listen
     *     for track information updates. If this parameter is specified, only the specified callback is
     *     unregistered. Otherwise, all callbacks associated with the **trackInfoUpdate** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offTrackInfoUpdate(callback!: ?Callback1Argument<Array<MediaDescription>> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.trackInfoUpdateList_, avPlayerImpl.trackInfoUpdateMutex_, cb,
                FfiMediaAVPlayerOffTrackInfoUpdate, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.trackInfoUpdateList_, avPlayerImpl.trackInfoUpdateMutex_,
                FfiMediaAVPlayerOffTrackInfoUpdateAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from update events of the maximum amplitude.
     *
     * @param { ?Callback1Argument<Array<Float32>> } [callback] - Callback that has been registered to listen for amplitude
     *     updates. If this parameter is specified, only the specified callback is unregistered. Otherwise, all
     *     callbacks associated with the **amplitudeUpdate** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offAmplitudeUpdate(callback!: ?Callback1Argument<Array<Float32>> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.amplitudeUpdateList_, avPlayerImpl.amplitudeUpdateMutex_, cb,
                FfiMediaAVPlayerOffAmplitudeUpdate, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.amplitudeUpdateList_, avPlayerImpl.amplitudeUpdateMutex_,
                FfiMediaAVPlayerOffAmplitudeUpdateAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the AVPlayer state change event.
     *
     * @param { ?OnAVPlayerStateChangeHandle } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **stateChange** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offStateChange(callback!: ?OnAVPlayerStateChangeHandle = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.stateChangeList_, avPlayerImpl.stateChangeMutex_, cb,
                FfiMediaAVPlayerOffStateChange, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.stateChangeList_, avPlayerImpl.stateChangeMutex_,
                FfiMediaAVPlayerOffStateChangeAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the video size change event.
     *
     * @param { ?OnVideoSizeChangeHandler } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **videoSizeChange** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offVideoSizeChange(callback!: ?OnVideoSizeChangeHandler = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.videoSizeChangeList_, avPlayerImpl.videoSizeChangeMutex_, cb,
                FfiMediaAVPlayerOffVideoSizeChange, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.videoSizeChangeList_, avPlayerImpl.videoSizeChangeMutex_,
                FfiMediaAVPlayerOffVideoSizeChangeAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the track selection change event.
     *
     * @param { ?OnTrackChangeHandler } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **trackChange** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offTrackChange(callback!: ?OnTrackChangeHandler = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.trackChangeList_, avPlayerImpl.trackChangeMutex_, cb,
                FfiMediaAVPlayerOffTrackChange, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.trackChangeList_, avPlayerImpl.trackChangeMutex_,
                FfiMediaAVPlayerOffTrackChangeAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the buffering update event.
     *
     * @param { ?OnBufferingUpdateHandler } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **bufferingUpdate** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offBufferingUpdate(callback!: ?OnBufferingUpdateHandler = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.bufferingUpdateList_, avPlayerImpl.bufferingUpdateMutex_, cb,
                FfiMediaAVPlayerOffBufferingUpdate, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.bufferingUpdateList_, avPlayerImpl.bufferingUpdateMutex_,
                FfiMediaAVPlayerOffBufferingUpdateAll, avPlayerImpl.id, "AVPlayer")
        }
    }

    /**
     * Unsubscribes from the playback rate change completion event.
     *
     * @param { ?OnPlaybackRateDone } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **playbackRateDone** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVPlayer"
    ]
    public func offPlaybackRateDone(callback!: ?OnPlaybackRateDone = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avPlayerImpl.playbackRateDoneList_, avPlayerImpl.playbackRateDoneMutex_,
                cb, FfiMediaAVPlayerOffPlaybackRateDone, avPlayerImpl.id, "AVPlayer")
            case None => offMediaCallbackAll(avPlayerImpl.playbackRateDoneList_, avPlayerImpl.playbackRateDoneMutex_,
                FfiMediaAVPlayerOffPlaybackRateDoneAll, avPlayerImpl.id, "AVPlayer")
        }
    }
}
