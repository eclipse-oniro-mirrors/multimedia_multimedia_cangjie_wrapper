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
import ohos.ffi.{Callback1Param, RemoteDataLite, SUCCESS_CODE, releaseFFIData}
import ohos.labels.APILevel
import ohos.multimedia.audio.AudioCapturerChangeInfo

import std.sync.Mutex

class AVRecorderImpl <: RemoteDataLite {
    // 每事件为单槽存储（后注册覆盖先注册）
    // 字段值 = (用户回调, lambdaId)；None代表该事件当前无生效回调
    let errorMutex_ = Mutex()
    let stateChangeMutex_ = Mutex()
    let audioCapturerChangeMutex_ = Mutex()
    var errorCb_: ?(CallbackObject, Int64) = None
    var stateChangeCb_: ?(CallbackObject, Int64) = None
    var audioCapturerChangeCb_: ?(CallbackObject, Int64) = None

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
 * Creates an AVRecorder instance. This API uses an asynchronous callback to return the result.
 *
 * > **NOTE**
 * >
 * > An application can create multiple AVRecorder instances. However, because the device shares a common audio
 * > channel, only one instance can record audio at a time. Any attempt to create the second instance for audio
 * > recording fails due to audio channel conflicts.
 *
 * @param { AsyncCallback<AVRecorder> } callback - Callback function, which returns an **AVRecorder**
 * instance for
 *     recording audio and video. Otherwise, **null** is returned.
 * @throws { BusinessException } 5400101 - No memory. Return by callback.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder",
    throwexception: true
]
public func createAVRecorder(callback: AsyncCallback<AVRecorder>): Unit {
    spawn { =>
        var errCode: Int32 = 0
        let id = unsafe { FfiOHOSMediaAVRecorderCreateAVRecorder(inout errCode) }
        if (id <= 0) {
            errCode = MEDIA_MEMORY_ERROR
        }
        if (errCode != SUCCESS_CODE) {
            let errorCode = codeTransform(errCode)
            AV_PLAYER_LOG.error("AVRecorder createAVRecorder failed: ${getErrorMsg(errorCode)}")
            callback(Some(BusinessException(errorCode, getErrorMsg(errorCode))), None)
            return
        }
        callback(None, Some(AVRecorder(id)))
    }
}

/**
 * AVRecorder is a class for audio and video recording management. It provides APIs to record media assets. Before
 * calling any API in AVRecorder, you must use
 * createAVRecorder() to
 * create an AVRecorder instance.
 *
 * For details about the audio and video recording demo, see
 * Audio Recording and
 * Video Recording.
 *
 * > **NOTE**
 * >
 * > > To use the camera to record videos, the camera module is required. For details about how to use the APIs
 * > provided by the camera module, see Camera Management.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVRecorder"
]
public class AVRecorder {
    private var avRecorderImpl: AVRecorderImpl

    init(id: Int64) {
        this.avRecorderImpl = AVRecorderImpl(id)
    }

    /**
     * Sets audio and video recording parameters. This API uses an asynchronous callback to return the result.
     *
     * @param { AVRecorderConfig } config - Audio and video recording parameters to set.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 201 - Permission denied. Return by callback.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        permission: "ohos.permission.MICROPHONE",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func prepare(config: AVRecorderConfig, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let cConfig = CAVRecorderConfig(config)
            let errCode = unsafe { FfiOHOSMediaAVRecorderPrepare(avRecorderImpl.id, cConfig) }
            cConfig.free()
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "prepare")
        }
    }

    /**
     * Obtains the real-time configuration of this AVRecorder. This API uses an asynchronous callback to return the
     * result.
     *
     * This API can be called only after
     * prepare() is called.
     *
     * @param { AsyncCallback<AVRecorderConfig> } callback - Callback used to return the result. If
     * the operation is
     *     successful, **err** is **undefined** and **data** is the real-time configuration obtained;
     *     otherwise, **err**
     *     is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getAVRecorderConfig(callback: AsyncCallback<AVRecorderConfig>): Unit {
        spawn {
            var errCode: Int32 = 0
            let cConfig = unsafe { FfiOHOSMediaAVRecorderGetAVRecorderConfig(avRecorderImpl.id, inout errCode) }
            if (errCode == SUCCESS_CODE) {
                // 成功路径：C++ malloc 的字符串由 toCJConfig 消费式释放
                let config = cConfig.toCJConfig()
                invokeAsyncCallbackData(callback, errCode, config, "AVRecorder", "getAVRecorderConfig")
            } else {
                // 失败路径：C++ 返回零初始化结构（无 malloc）；free 兜底防部分填充场景（全空指针防护）
                cConfig.free()
                let errorCode = codeTransform(errCode)
                AV_PLAYER_LOG.error("AVRecorder getAVRecorderConfig failed: ${getErrorMsg(errorCode)}")
                callback(Some(BusinessException(errorCode, getErrorMsg(errorCode))), None)
            }
        }
    }

    /**
     * Obtains the surface required for recording. This API uses an asynchronous callback to return the result.
     *
     * The caller obtains the surface buffer from this surface and fills in the corresponding video data.
     *
     * Note that the video data must carry the timestamp (in ns) and buffer size, and the start time of the timestamp
     * must be based on the system startup time.
     *
     * This API can be called only after the
     * prepare() API is
     * called.
     *
     * @param { AsyncCallback<String> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined** and **data** is the surface ID obtained; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getInputSurface(callback: AsyncCallback<String>): Unit {
        spawn {
            var errCode: Int32 = 0
            let cSurface = unsafe { FfiOHOSMediaAVRecorderGetInputSurface(avRecorderImpl.id, inout errCode) }
            let surface = if (cSurface.isNull()) {
                ""
            } else {
                cSurface.toString()
            }
            unsafe {
                if (!cSurface.isNull()) {
                    LibC.free(cSurface)
                }
            }
            invokeAsyncCallbackData(callback, errCode, surface, "AVRecorder", "getInputSurface")
        }
    }

    /**
     * Updates the video rotation angle, in degrees. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the prepare() event
     * is triggered and before the start() API is called.
     *
     * @param { Int32 } rotation - Rotation angle, which can only be 0, 90, 180, or 270 degrees.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func updateRotation(rotation: Int32, callback: AsyncCallback<Unit>): Unit {
        // 参数校验：仅支持 0/90/180/270
        if (rotation != 0 && rotation != 90 && rotation != 180 && rotation != 270) {
            AV_PLAYER_LOG.error("AVRecorder updateRotation failed: rotation ${rotation} is not supported, should be 0, 90, 180 or 270")
            throw BusinessException(401, "The rotation parameter value should be one of the following values: 0, 90, 180, 270.")
        }
        spawn {
            var errCode: Int32 = 0
            unsafe { FfiOHOSMediaAVRecorderUpdateRotation(avRecorderImpl.id, rotation, inout errCode) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "updateRotation")
        }
    }

    /**
     * Starts video recording. This API uses an asynchronous callback to return the result.
     *
     * For audio-only recording, this API can be called only after the
     * prepare() API is
     * called. For video-only recording, this API can be called only after the
     * getInputSurface() API is called.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func start(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiOHOSMediaAVRecorderStart(avRecorderImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "start")
        }
    }

    /**
     * Pauses video recording. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the start() API
     * is called. You can call resume() to resume
     * recording.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func pause(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiOHOSMediaAVRecorderPause(avRecorderImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "pause")
        }
    }

    /**
     * Resumes video recording. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the pause() API
     * is called.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func resume(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiOHOSMediaAVRecorderResume(avRecorderImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "resume")
        }
    }

    /**
     * Stops video recording. This API uses an asynchronous callback to return the result.
     *
     * This API can be called only after the start() or
     * pause() API is called.
     *
     * For audio-only recording, you can call
     * prepare() again for re
     * -recording. For video-only recording or audio and video recording, you can call
     * prepare() and
     * getInputSurface() again for re-
     * recording.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func stop(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiOHOSMediaAVRecorderStop(avRecorderImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "stop")
        }
    }

    /**
     * Resets audio and video recording. This API uses an asynchronous callback to return the result.
     *
     * For audio-only recording, you can call
     * prepare() again for re
     * -recording. For video-only recording or audio and video recording, you can call
     * prepare() and
     * getInputSurface() again for re-
     * recording.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operate not permit. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func reset(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiOHOSMediaAVRecorderReset(avRecorderImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "reset")
        }
    }

    /**
     * Releases the audio and video recording resources. This API uses an asynchronous callback to return the result.
     *
     * After the resources are released, you can no longer perform any operation on the AVRecorder instance.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the
     *     operation is successful, **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiOHOSMediaAVRecorderRelease(avRecorderImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "AVRecorder", "release")
        }
    }

    /**
     * Obtains the maximum amplitude of the current audio capturer. This API uses an asynchronous callback to
     * return the
     * result.
     *
     * This API can be called only after the
     * prepare() API is
     * called. If this API is called after stop() is
     * successfully called, an error is reported.
     *
     * The return value is the maximum amplitude within the duration from the time the maximum amplitude is obtained
     * last time to the current time. For example, if you have obtained the maximum amplitude at 1s and you call this
     * API again at 2s, then the return value is the maximum amplitude within the duration from 1s to 2s.
     *
     * @param { AsyncCallback<Int32> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined** and **data** is the maximum amplitude obtained; otherwise, **err** is an error
     *     object.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getAudioCapturerMaxAmplitude(callback: AsyncCallback<Int32>): Unit {
        spawn {
            var errCode: Int32 = 0
            let amplitude = unsafe { FfiOHOSMediaAVRecorderGetAudioCapturerMaxAmplitude(avRecorderImpl.id, inout errCode) }
            invokeAsyncCallbackData(callback, errCode, amplitude, "AVRecorder", "getAudioCapturerMaxAmplitude")
        }
    }

    /**
     * Obtains available encoders. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Array<EncoderInfo>> } callback - Callback used to return the result. If
     * the operation is
     *     successful, **err** is **undefined** and **data** is the available encoders obtained; otherwise, **err** is
     *     an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getAvailableEncoder(callback: AsyncCallback<Array<EncoderInfo>>): Unit {
        spawn {
            var errCode: Int32 = 0
            let carr = unsafe { FfiOHOSMediaAVRecorderGetEncoderInfo(avRecorderImpl.id, inout errCode) }
            let arr = carr.toEncoderInfoArray()
            invokeAsyncCallbackData(callback, errCode, arr, "AVRecorder", "getAvailableEncoder")
        }
    }

    /**
     * Obtains the information about the current audio capturer. This API uses an asynchronous callback to return
     * the result.
     *
     * This API can be called only after the prepare() API is called. If this API is called after stop()
     * is successfully called, an error is reported.
     *
     * @param { AsyncCallback<AudioCapturerChangeInfo> } callback - Callback used to return the result. If
     * the operation is
     *     successful, **err** is **undefined** and **data** is the AudioCapturerChangeInfo object obtained;
     *     otherwise, **err**
     *     is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func getCurrentAudioCapturerInfo(callback: AsyncCallback<AudioCapturerChangeInfo>): Unit {
        spawn {
            var errCode: Int32 = 0
            let cInfo = unsafe { FfiOHOSMediaAVRecorderGetCurrentAudioCapturerInfo(avRecorderImpl.id, inout errCode) }
            // FFI 返回方向：C++ malloc 后无人释放，仓颉侧先完成只读转换，再释放 deviceDescriptors
            if (errCode == SUCCESS_CODE) {
                unsafe {
                    let info = cAudioCapturerChangeInfoToAudio(cInfo)
                    cInfo.free()
                    invokeAsyncCallbackData(callback, errCode, info, "AVRecorder", "getCurrentAudioCapturerInfo")
                }
            } else {
                cInfo.free()
                let errorCode = codeTransform(errCode)
                AV_PLAYER_LOG.error("AVRecorder getCurrentAudioCapturerInfo failed: ${getErrorMsg(errorCode)}")
                callback(Some(BusinessException(errorCode, getErrorMsg(errorCode))), None)
            }
        }
    }

    /**
     * Subscribes to AVRecorder errors. This event is used only for error prompt and does not require the user to
     * stop recording control. If the AVRecorderState is also switched to error, call reset() or release()
     * to exit the recording.
     *
     * An application can subscribe to only one AVRecorder error event. When the application initiates multiple
     * subscriptions to this event, the last subscription is applied.
     * This event is triggered when an error occurs during recording.
     *
     * @param { Callback0Argument } callback - Callback invoked when the event is triggered.
     * @throws { BusinessException } 201 - Permission denied.
     * @throws { BusinessException } 801 - Capability not supported.
     * @throws { BusinessException } 5400101 - No memory.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400103 - I/O error.
     * @throws { BusinessException } 5400104 - Time out.
     * @throws { BusinessException } 5400105 - Service died.
     * @throws { BusinessException } 5400106 - Unsupported format.
     * @throws { BusinessException } 5400107 - Audio interrupted.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func onError(callback: Callback0Argument): Unit {
        synchronized(avRecorderImpl.errorMutex_) {
            var oldLambdaId: ?Int64 = None
            if (let Some((registered, lambdaId)) <- avRecorderImpl.errorCb_) {
                if (refEq(registered, callback)) {
                    AV_PLAYER_LOG.info("AVRecorder onError: The callback is already registered")
                    return
                }
                oldLambdaId = lambdaId
            }
            unsafe {
                // onError 契约要求错误码随事件上报（value.code 已是 ExtAPI9 口径）；
                // C++ 适配层在调用后 free(errorInfo.msg)，此处先取 String 再上报
                let wrapper = {value: CErrorInfo =>
                    let msg = value.msg.toString()
                    AV_PLAYER_LOG.error("AVRecorder onError: ${value.code}, ${msg}")
                    callback.invoke(Some(BusinessException(value.code, msg)))}
                let lambdaData = Callback1Param<CErrorInfo, Unit>(wrapper)
                let errCode = FfiOHOSMediaAVRecorderOn(avRecorderImpl.id, RECORDER_EVENT_ERROR, lambdaData.getID())
                throwIfNotSuccess(errCode, "AVRecorder", "onError")
                avRecorderImpl.errorCb_ = (callback, lambdaData.getID())
            }
            // 释放被覆盖旧 lambda 的 FFIData
            if (let Some(id) <- oldLambdaId) {
                releaseFFIData(id)
            }
        }
    }

    /**
     * Subscribes to the AVRecorder state change event. The event is triggered when the AVRecorder switches from the current state to the target state.
     *
     * @param { OnAVRecorderStateChangeHandler } callback - Callback invoked when the event is triggered.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400105 - Service died.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func onStateChange(callback: OnAVRecorderStateChangeHandler): Unit {
        synchronized(avRecorderImpl.stateChangeMutex_) {
            var oldLambdaId: ?Int64 = None
            if (let Some((registered, lambdaId)) <- avRecorderImpl.stateChangeCb_) {
                if (refEq(registered, callback)) {
                    AV_PLAYER_LOG.info("AVRecorder onStateChange: The callback is already registered")
                    return
                }
                oldLambdaId = lambdaId
            }
            unsafe {
                // C++ 适配层在调用后 free(handler.state)，此处只读
                let wrapper = {value: CStateChangeHandler =>
                    callback.invoke(None, AVRecorderState.parse(value.state.toString()),
                        StateChangeReason.parse(value.reason))}
                let lambdaData = Callback1Param<CStateChangeHandler, Unit>(wrapper)
                let errCode = FfiOHOSMediaAVRecorderOn(avRecorderImpl.id, RECORDER_EVENT_STATE_CHANGE,
                    lambdaData.getID())
                throwIfNotSuccess(errCode, "AVRecorder", "onStateChange")
                avRecorderImpl.stateChangeCb_ = (callback, lambdaData.getID())
            }
            // 释放被覆盖旧 lambda 的 FFIData
            if (let Some(id) <- oldLambdaId) {
                releaseFFIData(id)
            }
        }
    }

    /**
     * Subscribes to audio capturer change events. The event is triggered when the audio capturer configuration changes.
     *
     * @param { Callback1Argument<AudioCapturerChangeInfo> } callback - Callback invoked when the event is triggered.
     * @throws { BusinessException } 5400102 - Operation not allowed.
     * @throws { BusinessException } 5400105 - Service died.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder",
        throwexception: true
    ]
    public func onAudioCapturerChange(callback: Callback1Argument<AudioCapturerChangeInfo>): Unit {
        synchronized(avRecorderImpl.audioCapturerChangeMutex_) {
            var oldLambdaId: ?Int64 = None
            if (let Some((registered, lambdaId)) <- avRecorderImpl.audioCapturerChangeCb_) {
                if (refEq(registered, callback)) {
                    AV_PLAYER_LOG.info("AVRecorder onAudioCapturerChange: The callback is already registered")
                    return
                }
                oldLambdaId = lambdaId
            }
            unsafe {
                // C++ 适配层在调用后 FreeCArrDeviceDescriptor，此处只读转换后投递
                let wrapper = {value: CAudioCapturerChangeInfo =>
                    callback.invoke(None, cAudioCapturerChangeInfoToAudio(value))}
                let lambdaData = Callback1Param<CAudioCapturerChangeInfo, Unit>(wrapper)
                let errCode = FfiOHOSMediaAVRecorderOn(avRecorderImpl.id, RECORDER_EVENT_AUDIO_CAPTURE_CHANGE,
                    lambdaData.getID())
                throwIfNotSuccess(errCode, "AVRecorder", "onAudioCapturerChange")
                avRecorderImpl.audioCapturerChangeCb_ = (callback, lambdaData.getID())
            }
            // 释放被覆盖旧 lambda 的 FFIData
            if (let Some(id) <- oldLambdaId) {
                releaseFFIData(id)
            }
        }
    }

    /**
     * Unsubscribes from AVRecorder errors. After the unsubscription,
     * your application can no longer receive AVRecorder errors.
     *
     * @param { ?Callback0Argument } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **error** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func offError(callback!: ?Callback0Argument = None): Unit {
        synchronized(avRecorderImpl.errorMutex_) {
            match (callback) {
                case Some(cb) => offErrorWithCallback(cb)
                case None => offErrorAll()
            }
        }
    }

    /**
     * Unsubscribes from the AVRecorder state change event.
     *
     * @param { ?OnAVRecorderStateChangeHandler } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **stateChange** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func offStateChange(callback!: ?OnAVRecorderStateChangeHandler = None): Unit {
        synchronized(avRecorderImpl.stateChangeMutex_) {
            match (callback) {
                case Some(cb) => offStateChangeWithCallback(cb)
                case None => offStateChangeAll()
            }
        }
    }

    /**
     * Unsubscribes from audio capturer change events.
     *
     * @param { ?Callback1Argument<AudioCapturerChangeInfo> } [callback] - Callback invoked when the event is triggered.
     *     If this parameter is specified, only the specified callback is unregistered.
     *     Otherwise, all callbacks associated with the **audioCapturerChange** event will be
     *     unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public func offAudioCapturerChange(callback!: ?Callback1Argument<AudioCapturerChangeInfo> = None): Unit {
        synchronized(avRecorderImpl.audioCapturerChangeMutex_) {
            match (callback) {
                case Some(cb) => offAudioCapturerChangeWithCallback(cb)
                case None => offAudioCapturerChangeAll()
            }
        }
    }

    private func offErrorWithCallback(cb: Callback0Argument): Unit {
        if (let Some((registered, lambdaId)) <- avRecorderImpl.errorCb_) {
            if (refEq(registered, cb)) {
                offRecorderEventWithCallbackId(avRecorderImpl.id, RECORDER_EVENT_ERROR, lambdaId, "offError")
                avRecorderImpl.errorCb_ = None
                return
            }
        }
        AV_PLAYER_LOG.info("AVRecorder offError: The callback is not registered")
    }

    private func offErrorAll(): Unit {
        if (let Some((_, lambdaId)) <- avRecorderImpl.errorCb_) {
            offRecorderEventAll(avRecorderImpl.id, RECORDER_EVENT_ERROR, lambdaId, "offError")
            avRecorderImpl.errorCb_ = None
        } else {
            AV_PLAYER_LOG.info("AVRecorder offError: The event is not registered")
        }
    }

    private func offStateChangeWithCallback(cb: OnAVRecorderStateChangeHandler): Unit {
        if (let Some((registered, lambdaId)) <- avRecorderImpl.stateChangeCb_) {
            if (refEq(registered, cb)) {
                offRecorderEventWithCallbackId(avRecorderImpl.id, RECORDER_EVENT_STATE_CHANGE, lambdaId, "offStateChange")
                avRecorderImpl.stateChangeCb_ = None
                return
            }
        }
        AV_PLAYER_LOG.info("AVRecorder offStateChange: The callback is not registered")
    }

    private func offStateChangeAll(): Unit {
        if (let Some((_, lambdaId)) <- avRecorderImpl.stateChangeCb_) {
            offRecorderEventAll(avRecorderImpl.id, RECORDER_EVENT_STATE_CHANGE, lambdaId, "offStateChange")
            avRecorderImpl.stateChangeCb_ = None
        } else {
            AV_PLAYER_LOG.info("AVRecorder offStateChange: The event is not registered")
        }
    }

    private func offAudioCapturerChangeWithCallback(cb: Callback1Argument<AudioCapturerChangeInfo>): Unit {
        if (let Some((registered, lambdaId)) <- avRecorderImpl.audioCapturerChangeCb_) {
            if (refEq(registered, cb)) {
                offRecorderEventWithCallbackId(avRecorderImpl.id, RECORDER_EVENT_AUDIO_CAPTURE_CHANGE, lambdaId, "offAudioCapturerChange")
                avRecorderImpl.audioCapturerChangeCb_ = None
                return
            }
        }
        AV_PLAYER_LOG.info("AVRecorder offAudioCapturerChange: The callback is not registered")
    }

    private func offAudioCapturerChangeAll(): Unit {
        if (let Some((_, lambdaId)) <- avRecorderImpl.audioCapturerChangeCb_) {
            offRecorderEventAll(avRecorderImpl.id, RECORDER_EVENT_AUDIO_CAPTURE_CHANGE, lambdaId, "offAudioCapturerChange")
            avRecorderImpl.audioCapturerChangeCb_ = None
        } else {
            AV_PLAYER_LOG.info("AVRecorder offAudioCapturerChange: The event is not registered")
        }
    }

    /**
     * AVRecorder state. It can be used as a query parameter when the AVRecorder is in any state.
     *
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVRecorder"
    ]
    public prop state: AVRecorderState {
        get() {
            var errCode: Int32 = 0
            let cState = unsafe { FfiOHOSMediaAVRecorderGetState(avRecorderImpl.id, inout errCode) }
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
            throwIfNotSuccess(errCode, "AVRecorder", "get state")
            return AVRecorderState.parse(stateStr)
        }
    }
}


/// 精确注销指定事件（按 lambdaId 调 OffWithCallbackId 并释放对应 FFIData）。
private func offRecorderEventWithCallbackId(id: Int64, event: Int32, lambdaId: Int64,
    funcName: String): Unit {
    let errCode = unsafe { FfiOHOSMediaAVRecorderOffWithCallbackId(id, event, lambdaId) }
    throwIfNotSuccess(errCode, "AVRecorder", funcName)
    releaseFFIData(lambdaId)
}

/// 全量注销指定事件（调 Off 并释放当前已注册回调的 FFIData）。
private func offRecorderEventAll(id: Int64, event: Int32, lambdaId: Int64,
    funcName: String): Unit {
    let errCode = unsafe { FfiOHOSMediaAVRecorderOff(id, event) }
    throwIfNotSuccess(errCode, "AVRecorder", funcName)
    releaseFFIData(lambdaId)
}
