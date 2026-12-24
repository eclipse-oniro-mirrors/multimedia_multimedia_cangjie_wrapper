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

import ohos.business_exception.{AsyncCallback, BusinessException}
import ohos.callback_invoke.{Callback0Argument, Callback1Argument, CallbackObject}
import ohos.ffi.{Callback0Param, Callback1Param, Callback2Param, RemoteDataLite, SUCCESS_CODE, releaseFFIData}
import ohos.labels.APILevel

import std.collection.ArrayList
import std.sync.Mutex

class AVTranscoderConfigImpl {
    var audioBitrate_: ?Int32 = None
    var audioCodec_: ?CodecMimeType = None
    var fileFormat_: ?ContainerFormatType = None
    var videoBitrate_: ?Int32 = None
    var videoCodec_: ?CodecMimeType = None
    var videoFrameWidth_: ?Int32 = None
    var videoFrameHeight_: ?Int32 = None
}

/**
 * Creates an AVTranscoder instance. This API uses an asynchronous callback to return the result.
 *
 * > **NOTE**
 * >
 * > A maximum of 2 AVTranscoder instances can be created.
 *
 * @param { AsyncCallback<AVTranscoder> } callback - Callback used to return the result. If the
 *     operation is successful, an AVTranscoder instance is returned; otherwise, **null** is returned. The
 *     instance can be used for video transcoding.
 * @throws { BusinessException } 5400101 - No memory. Return by callback.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
    throwexception: true
]
public func createAVTranscoder(callback: AsyncCallback<AVTranscoder>): Unit {
    var errCode: Int32 = 0
    let id = unsafe { FfiAVTranscoderCreateAVTranscoder(inout errCode) }
    if (errCode != SUCCESS_CODE || id <= 0) {
        let finalCode = if (errCode != SUCCESS_CODE) {
            errCode
        } else {
            MEDIA_MEMORY_ERROR
        }
        let errorCode = codeTransform(finalCode)
        AV_PLAYER_LOG.error("AVTranscoder createAVTranscoder failed: ${getErrorMsg(errorCode)}")
        callback(Some(BusinessException(errorCode, getErrorMsg(errorCode))), None)
        return
    }
    callback(None, Some(AVTranscoder(id)))
}

/**
 * Describes the video transcoding parameters.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
]
public class AVTranscoderConfig {
    private var avTranscoderConfigImpl: AVTranscoderConfigImpl

    /**
     * Bitrate of the output audio, in bit/s. The value range is [1-500000]. The default value is 48 kbit/s.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop audioBitrate: ?Int32 {
        get() {
            return avTranscoderConfigImpl.audioBitrate_
        }
        set(value) {
            avTranscoderConfigImpl.audioBitrate_ = value
        }
    }

    /**
     * Encoding format of the output audio. Currently, only AAC is supported. The default value is **AudioAac**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop audioCodec: ?CodecMimeType {
        get() {
            return avTranscoderConfigImpl.audioCodec_
        }
        set(value) {
            avTranscoderConfigImpl.audioCodec_ = value
        }
    }

    /**
     * Container format of the output video file. Currently, MP4 and M4A are supported.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop fileFormat: ContainerFormatType {
        get() {
            return avTranscoderConfigImpl.fileFormat_ ?? ContainerFormatType.CftMpeg4
        }
        set(value) {
            avTranscoderConfigImpl.fileFormat_ = Some(value)
        }
    }

    /**
     * Bitrate of the output video, in bit/s. The default bitrate depends on the resolution of the output video.
     * The default bitrate is 1 Mbit/s for the resolution in the range [240p, 480P],
     * 2 Mbit/s for the range (480P,720P], 4 Mbit/s for the range (720P,1080P], and 8 Mbit/s for 1080p or higher.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop videoBitrate: ?Int32 {
        get() {
            return avTranscoderConfigImpl.videoBitrate_
        }
        set(value) {
            avTranscoderConfigImpl.videoBitrate_ = value
        }
    }

    /**
     * Encoding format of the output video. If the specified format is not supported, prepare will faile.
     * Default value: AudioAac
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop videoCodec: ?CodecMimeType {
        get() {
            return avTranscoderConfigImpl.videoCodec_
        }
        set(value) {
            avTranscoderConfigImpl.videoCodec_ = value
        }
    }

    /**
     * Width of the output video frame, in px. The value range is [240 - 3840].
     * The default value is the width of the source video frame.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop videoFrameWidth: ?Int32 {
        get() {
            return avTranscoderConfigImpl.videoFrameWidth_
        }
        set(value) {
            avTranscoderConfigImpl.videoFrameWidth_ = value
        }
    }

    /**
     * Height of the output video frame, in px. The value range is [240 - 2160].
     * The default value is the height of the source video frame.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public mut prop videoFrameHeight: ?Int32 {
        get() {
            return avTranscoderConfigImpl.videoFrameHeight_
        }
        set(value) {
            avTranscoderConfigImpl.videoFrameHeight_ = value
        }
    }

    // the raw optional is required: unset fileFormat must reach native (prepare fails with 401), not the getter's CftMpeg4 fallback
    internal prop fileFormatRaw: ?ContainerFormatType {
        get() {
            return avTranscoderConfigImpl.fileFormat_
        }
    }

    /**
     * A constructor used to create an AVTranscoderConfig.
     *
     * @param { ?Int32 } [audioBitrate] - Bitrate of the output audio, in bit/s. The value range is [1-500000]. The
     * default value is 48 kbit/s.
     * @param { ?CodecMimeType } [audioCodec] - Encoding format of the output video. If the specified format is not supported, prepare will faile.
     * The default value is **AudioAac**.
     * @param { ?ContainerFormatType } fileFormat - Container format of the output video file. Currently, MP4 and M4A
     * are supported.
     * @param { ?Int32 } [videoBitrate] - Bitrate of the output video, in bit/s. The default bitrate depends on the
     * resolution of the output video. The default bitrate is 1 Mbit/s for the resolution in the range [240p, 480P], 2
     * Mbit/s for the range (480P,720P], 4 Mbit/s for the range (720P,1080P], and 8 Mbit/s for 1080p or higher.
     * @param { ?CodecMimeType } [videoCodec] - Encoding format of the output video. Currently, only AVC and HEVC are
     * supported. If the source video is in HEVC format, the default value is **VideoHevc**. Otherwise, the default
     * value is **VideoAvc**.
     * @param { ?Int32 } [videoFrameWidth] - Width of the output video frame, in px. The value range is [240 - 3840]. The
     * default value is the width of the source video frame.
     * @param { ?Int32 } [videoFrameHeight] - Height of the output video frame, in px. The value range is [240 - 2160].
     * The default value is the height of the source video frame.
     */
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
        this.avTranscoderConfigImpl = AVTranscoderConfigImpl()
        this.avTranscoderConfigImpl.audioBitrate_ = audioBitrate
        this.avTranscoderConfigImpl.audioCodec_ = audioCodec
        this.avTranscoderConfigImpl.fileFormat_ = fileFormat
        this.avTranscoderConfigImpl.videoBitrate_ = videoBitrate
        this.avTranscoderConfigImpl.videoCodec_ = videoCodec
        this.avTranscoderConfigImpl.videoFrameWidth_ = videoFrameWidth
        this.avTranscoderConfigImpl.videoFrameHeight_ = videoFrameHeight
    }
}

class AVTranscoderImpl <: RemoteDataLite {
    let completeList_ = ArrayList<(CallbackObject, Int64)>()
    let completeMutex_ = Mutex()
    let errorList_ = ArrayList<(CallbackObject, Int64)>()
    let errorMutex_ = Mutex()
    let progressUpdateList_ = ArrayList<(CallbackObject, Int64)>()
    let progressUpdateMutex_ = Mutex()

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
 * AVTranscoder is a transcoding management class. It provides APIs to transcode videos. Before calling any API in
 * AVTranscoder, you must use createAVTranscoder() to
 * create an AVTranscoder instance.
 *
 * For details about the AVTranscoder demo, see
 * Using AVTranscoder for Transcoding.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
]
public class AVTranscoder {
    private var avTranscoderImpl: AVTranscoderImpl

    init(id: Int64) {
        this.avTranscoderImpl = AVTranscoderImpl(id)
    }

    /**
     * Source media file descriptor, which specifies the data source.
     *
     * There is a media file that stores continuous assets, the address offset is 0, and the byte length is 100. Its
     * file descriptor is **AVFileDescriptor { fd = resourceHandle; offset = 0; length = 100; }**.
     *
     * **NOTE**
     *
     * - After the resource handle (FD) is transferred to an AVTranscoder instance, do not use the resource handle to
     * perform other read and write operations, including but not limited to transferring this handle to
     * other AVPlayer,
     * AVMetadataExtractor, AVImageGenerator, or AVTranscoder instance.
     * - Competition occurs when multiple AVTranscoders use the same resource handle to read and write files at
     * the same
     * time, resulting in errors in obtaining data.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public mut prop fdSrc: AVFileDescriptor {
        get() {
            var errCode: Int32 = 0
            let cFd = unsafe { FfiAVTranscoderGetFdSrc(avTranscoderImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVTranscoder", "get fdSrc")
            return cFd.toCJObject()
        }
        set(value) {
            let errCode = unsafe { FfiAVTranscoderSetFdSrc(avTranscoderImpl.id, CAVFileDescriptor(value)) }
            throwIfNotSuccess(errCode, "AVTranscoder", "set fdSrc")
        }
    }

    /**
     * Destination media file descriptor, which specifies the data source. After creating an AVTranscoder
     * instance, you
     * must set both **fdSrc** and **fdDst**.
     *
     * **NOTE**
     *
     * - After the resource handle (FD) is transferred to an AVTranscoder instance, do not use the resource handle to
     * perform other read and write operations, including but not limited to transferring this handle to
     * other AVPlayer,
     * AVMetadataExtractor, AVImageGenerator, or AVTranscoder instance.
     * - Competition occurs when multiple AVTranscoders use the same resource handle to read and write files at
     * the same
     * time, resulting in errors in obtaining data.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public mut prop fdDst: Int32 {
        get() {
            var errCode: Int32 = 0
            let value = unsafe { FfiAVTranscoderGetFdDst(avTranscoderImpl.id, inout errCode) }
            throwIfNotSuccess(errCode, "AVTranscoder", "get fdDst")
            return value
        }
        set(value) {
            let errCode = unsafe { FfiAVTranscoderSetFdDst(avTranscoderImpl.id, value) }
            throwIfNotSuccess(errCode, "AVTranscoder", "set fdDst")
        }
    }

    /**
     * Sets video transcoding parameters. This API uses an asynchronous callback to return the result.
     *
     * @param { AVTranscoderConfig } config - Video transcoding parameters to set.<!--RP1--><!--RP1End-->
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     * @throws { BusinessException } 5400106 - Unsupported format. Returned by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func prepare(config: AVTranscoderConfig, callback: AsyncCallback<Unit>): Unit {
        let cConfig = CAVTransCoderConfig(config)
        let errCode = unsafe { FfiAVTranscoderPrepare(avTranscoderImpl.id, cConfig) }
        cConfig.free()
        invokeAsyncCallbackUnit(callback, errCode, "AVTranscoder", "prepare")
    }

    /**
     * Starts video transcoding. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the prepare() API is called.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func start(callback: AsyncCallback<Unit>): Unit {
        let errCode = unsafe { FfiAVTranscoderStart(avTranscoderImpl.id) }
        invokeAsyncCallbackUnit(callback, errCode, "AVTranscoder", "start")
    }

    /**
     * Pauses video transcoding. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the start() API is called. You can call
     * resume() to resume transcoding.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func pause(callback: AsyncCallback<Unit>): Unit {
        let errCode = unsafe { FfiAVTranscoderPause(avTranscoderImpl.id) }
        invokeAsyncCallbackUnit(callback, errCode, "AVTranscoder", "pause")
    }

    /**
     * Resumes video transcoding. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the pause() API is called.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func resume(callback: AsyncCallback<Unit>): Unit {
        let errCode = unsafe { FfiAVTranscoderResume(avTranscoderImpl.id) }
        invokeAsyncCallbackUnit(callback, errCode, "AVTranscoder", "resume")
    }

    /**
     * Cancels video transcoding. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the prepare(),
     * start(), pause(), or
     * resume() API is called.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func cancel(callback: AsyncCallback<Unit>): Unit {
        let errCode = unsafe { FfiAVTranscoderCancel(avTranscoderImpl.id) }
        invokeAsyncCallbackUnit(callback, errCode, "AVTranscoder", "cancel")
    }

    /**
     * Releases video transcoding resources. This API uses an asynchronous callback to return the result.
     *
     * After the resources are released, you can no longer perform any operation on the AVTranscoder instance.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        let errCode = unsafe { FfiAVTranscoderRelease(avTranscoderImpl.id) }
        invokeAsyncCallbackUnit(callback, errCode, "AVTranscoder", "release")
    }

    /**
     * Subscribes to the event indicating that transcoding is complete.
     * An application can subscribe to only one transcoding completion event.
     * When the application initiates multiple subscriptions to this event, the last subscription is applied.
     *
     * When this event is reported, the current transcoding operation is complete.
     * You need to call release() to exit the transcoding.
     *
     * @param { Callback0Argument } callback - Callback that has been registered to listen for
     *     transcoding completion events.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func onComplete(callback: Callback0Argument): Unit {
        synchronized(avTranscoderImpl.completeMutex_) {
            if (findCallbackObject(avTranscoderImpl.completeList_, callback)) {
                AV_PLAYER_LOG.error("AVTranscoder onComplete failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = { => callback.invoke(None)}
                let lambdaData = Callback0Param<Unit>(wrapper)
                let errCode = FfiAVTranscoderOnComplete(avTranscoderImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVTranscoder", "onComplete")
                avTranscoderImpl.completeList_.add((callback, lambdaData.getID()))
            }
        }
    }

    /**
     * Subscribes to AVTranscoder errors. If this event is reported, call release()
     * to exit the transcoding.
     *
     * An application can subscribe to only one AVTranscoder error event.
     * When the application initiates multiple subscriptions to this event, the last subscription is applied.
     *
     * @param { Callback0Argument } callback - Callback invoked when the event is triggered.
     * @throws { BusinessException } 801 - Capability not supported.
     * @throws { BusinessException } 5400101 - No memory.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400103 - I/O error.
     * @throws { BusinessException } 5400104 - Time out.
     * @throws { BusinessException } 5400105 - Service died.
     * @throws { BusinessException } 5400106 - Unsupported format.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func onError(callback: Callback0Argument): Unit {
        synchronized(avTranscoderImpl.errorMutex_) {
            if (findCallbackObject(avTranscoderImpl.errorList_, callback)) {
                AV_PLAYER_LOG.error("AVTranscoder onError failed: The callback is already registered")
                return
            }
            unsafe {
                // the error code travels with the event (ExtAPI9); C++ frees msg after the call
                let wrapper = {errCode: Int32, msg: CString =>
                    let message = msg.toString()
                    AV_PLAYER_LOG.error("AVTranscoder onError: ${errCode}, ${message}")
                    callback.invoke(Some(BusinessException(errCode, message)))}
                let lambdaData = Callback2Param<Int32, CString, Unit>(wrapper)
                let errCode = FfiAVTranscoderOnError(avTranscoderImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVTranscoder", "onError")
                avTranscoderImpl.errorList_.add((callback, lambdaData.getID()))
            }
        }
    }

    /**
     * Subscribes to transcoding progress updates. An application can subscribe to only one transcoding
     * progress update
     * event. When the application initiates multiple subscriptions to this event, the last subscription is applied.
     *
     * @param { Callback1Argument<Int32> } callback - Callback invoked when the event is triggered.
     *     **progress** is a number that indicates the current transcoding progress, in percentage.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func onProgressUpdate(callback: Callback1Argument<Int32>): Unit {
        synchronized(avTranscoderImpl.progressUpdateMutex_) {
            if (findCallbackObject(avTranscoderImpl.progressUpdateList_, callback)) {
                AV_PLAYER_LOG.error("AVTranscoder onProgressUpdate failed: The callback is already registered")
                return
            }
            unsafe {
                let wrapper = {progress: Int32 => callback.invoke(None, progress)}
                let lambdaData = Callback1Param<Int32, Unit>(wrapper)
                let errCode = FfiAVTranscoderOnProgressUpdate(avTranscoderImpl.id, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVTranscoder", "onProgressUpdate")
                avTranscoderImpl.progressUpdateList_.add((callback, lambdaData.getID()))
            }
        }
    }

    /**
     * Unsubscribes from the event indicating that transcoding is complete.
     * This event can be triggered by both user operations and the system.
     *
     * @param { ?Callback0Argument } [callback] - Callback that has been registered to listen for
     *     transcoding completion events.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **complete** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func offComplete(callback!: ?Callback0Argument = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avTranscoderImpl.completeList_, avTranscoderImpl.completeMutex_, cb,
                FfiAVTranscoderOffCompleteWithCallbackId, avTranscoderImpl.id, "AVTranscoder")
            case None => synchronized(avTranscoderImpl.completeMutex_) {
                if (avTranscoderImpl.completeList_.size == 0) {
                    AV_PLAYER_LOG.error("AVTranscoder offComplete failed: The event is not registered")
                    return
                }
                let errCode = unsafe { FfiAVTranscoderOffComplete(avTranscoderImpl.id) }
                throwIfNotSuccess(errCode, "AVTranscoder", "offComplete")
                avTranscoderImpl.completeList_.clear()
            }
        }
    }

    /**
     * Unsubscribes from AVTranscoder errors. After the unsubscription, your application can no longer
     * receive AVTranscoder errors.
     * This event is triggered when an error occurs during transcoding.
     *
     * @param { ?Callback0Argument } [callback] - Callback that has been registered to listen for
     * AVTranscoder errors.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **error** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func offError(callback!: ?Callback0Argument = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avTranscoderImpl.errorList_, avTranscoderImpl.errorMutex_, cb,
                FfiAVTranscoderOffErrorWithCallbackId, avTranscoderImpl.id, "AVTranscoder")
            case None => synchronized(avTranscoderImpl.errorMutex_) {
                if (avTranscoderImpl.errorList_.size == 0) {
                    AV_PLAYER_LOG.error("AVTranscoder offError failed: The event is not registered")
                    return
                }
                let errCode = unsafe { FfiAVTranscoderOffError(avTranscoderImpl.id) }
                throwIfNotSuccess(errCode, "AVTranscoder", "offError")
                avTranscoderImpl.errorList_.clear()
            }
        }
    }

    /**
     * Unsubscribes from transcoding progress updates.
     * This event can be triggered by both user operations and the system.
     *
     * @param { ?Callback1Argument<Int32> } [callback] - Called that has been registered to listen for progress updates.
     *     You are advised to use the default value because only the last registered callback is retained in
     *     the current allback mechanism.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **progressUpdate** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVTranscoder"
    ]
    public func offProgressUpdate(callback!: ?Callback1Argument<Int32> = None): Unit {
        match (callback) {
            case Some(cb) => offMediaCallback(avTranscoderImpl.progressUpdateList_, avTranscoderImpl.progressUpdateMutex_, cb,
                FfiAVTranscoderOffProgressUpdateWithCallbackId, avTranscoderImpl.id, "AVTranscoder")
            case None => synchronized(avTranscoderImpl.progressUpdateMutex_) {
                if (avTranscoderImpl.progressUpdateList_.size == 0) {
                    AV_PLAYER_LOG.error("AVTranscoder offProgressUpdate failed: The event is not registered")
                    return
                }
                let errCode = unsafe { FfiAVTranscoderOffProgressUpdate(avTranscoderImpl.id) }
                throwIfNotSuccess(errCode, "AVTranscoder", "offProgressUpdate")
                avTranscoderImpl.progressUpdateList_.clear()
            }
        }
    }
}
