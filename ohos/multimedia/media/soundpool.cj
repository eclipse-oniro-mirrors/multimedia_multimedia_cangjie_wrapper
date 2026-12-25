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
import ohos.ffi.{Callback0Param, Callback1Param, RemoteDataLite, SUCCESS_CODE, releaseFFIData}
import ohos.labels.APILevel
import ohos.multimedia.audio.{AudioRendererInfo, AudioRendererRate}

import std.sync.Mutex

class PlayParametersImpl {
    var leftVolume_: Float32 = 1.0
    var loop_: Int32 = 0
    var priority_: Int32 = 0
    var rightVolume_: Float32 = 1.0
    var rate_: AudioRendererRate = AudioRendererRate.RenderRateNormal
}

/**
 * Describes the playback parameters of the sound pool.
 *
 * These parameters are used to control the playback volume, number of loops, and priority.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.SoundPool"
]
public class PlayParameters {
    private var playParametersImpl: PlayParametersImpl

    /**
     * Playback rate. For details, see AudioRendererRate.
     * The default value is RenderRateNormal, corresponding to the enumerated value 0.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public mut prop rate: AudioRendererRate {
        get() {
            return playParametersImpl.rate_
        }
        set(value) {
            playParametersImpl.rate_ = value
        }
    }

    /**
     * Volume of the left channel. The value range is [0.0, 1.0], and the default value is **1.0**.
     *
     * When the volume exceeds the boundary value, the boundary value is automatically used.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public mut prop leftVolume: Float32 {
        get() {
            return playParametersImpl.leftVolume_
        }
        set(value) {
            playParametersImpl.leftVolume_ = value
        }
    }

    /**
     * Number of loops.
     *
     * If this parameter is set to a value greater than or equal to 0, the number of times the content is
     * actually played is the value of **loop** plus 1. If this parameter is set to a value less than 0, the
     * content is played repeatedly. The default value is **0**, indicating that the content is played only once.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public mut prop loop: Int32 {
        get() {
            return playParametersImpl.loop_
        }
        set(value) {
            playParametersImpl.loop_ = value
        }
    }

    /**
     * Priority for playing an audio stream. The value **0** indicates the lowest priority. A larger value
     * indicates a higher priority. The value must be an integer greater than or equal to 0. The default
     * value is **0**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public mut prop priority: Int32 {
        get() {
            return playParametersImpl.priority_
        }
        set(value) {
            playParametersImpl.priority_ = value
        }
    }

    /**
     * Volume of the right channel. Currently, the volume cannot be set separately for the left and right
     * channels. The volume set for the left channel is used. The value range is [0.0, 1.0], and the default
     * value is **1.0**.
     *
     * When the volume exceeds the boundary value, the boundary value is automatically used.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public mut prop rightVolume: Float32 {
        get() {
            return playParametersImpl.rightVolume_
        }
        set(value) {
            playParametersImpl.rightVolume_ = value
        }
    }

    /**
     * Constructs a PlayParameters.
     *
     * @param { ?Int32 } [loop] - Playback loop count.
     * @param { ?AudioRendererRate } [rate] - Playback rate.
     * @param { ?Float32 } [leftVolume] - Left channel volume.
     * @param { ?Float32 } [rightVolume] - Right channel volume.
     * @param { ?Int32 } [priority] - Playback priority.
     */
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
        this.playParametersImpl = PlayParametersImpl()
        if (let Some(loop) <- loop) {
            this.playParametersImpl.loop_ = loop
        }
        if (let Some(r) <- rate) {
            this.playParametersImpl.rate_ = r
        }
        if (let Some(leftVolume) <- leftVolume) {
            this.playParametersImpl.leftVolume_ = leftVolume
        }
        if (let Some(rightVolume) <- rightVolume) {
            this.playParametersImpl.rightVolume_ = rightVolume
        }
        if (let Some(priority) <- priority) {
            this.playParametersImpl.priority_ = priority
        }
    }
}

class SoundPoolImpl <: RemoteDataLite {
    // Single slot per event; lambdaId is bookkeeping only. Overwrite/off() drops the native std::function;
    // ~RemoteData then cleans the Cangjie entry via OHOSFFIReleaseFFIData. Never call releaseFFIData here:
    // it deletes from the native ffiDataStore_, where colliding ids remove unrelated objects.
    let loadCompleteMutex_ = Mutex()
    let playFinishedMutex_ = Mutex()
    let errorMutex_ = Mutex()
    var loadCompleteCb_: ?(CallbackObject, Int64) = None
    var playFinishedCb_: ?(CallbackObject, Int64) = None
    var errorCb_: ?(CallbackObject, Int64) = None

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
 * Implements a sound pool that provides APIs for loading, unloading, playing, and stopping playing system
 * sounds, setting the volume, and setting the number of loops. Before using these APIs, you must call
 * createSoundPool to create a SoundPool instance.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.SoundPool"
]
public class SoundPool {
    private var soundPoolImpl: SoundPoolImpl

    init(id: Int64) {
        this.soundPoolImpl = SoundPoolImpl(id)
    }

    /**
     * Loads a sound. This API uses an asynchronous callback to return the result.
     *
     * This API uses an asynchronous callback to obtain the resource ID. The input parameter URL is a string
     * starting with **fd://xx**, which is generated based on the file descriptor (FD) obtained.
     *
     * @param { String } uri - URI of the audio file to load. Generally, the URI starts with **fd://xx**.
     * @param { AsyncCallback<Int32> } callback - Callback used to return the sound ID. A valid value must
     *     be greater than 0.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func load(uri: String, callback: AsyncCallback<Int32>): Unit {
        let cUri = unsafe { LibC.mallocCString(uri) }
        spawn {
            var errCode: Int32 = 0
            let soundId = unsafe { FfiSoundPoolLoadURI(soundPoolImpl.id, cUri, inout errCode) }
            unsafe {
                if (!cUri.isNull()) {
                    LibC.free(cUri)
                }
            }
            invokeAsyncCallbackData(callback, errCode, soundId, "SoundPool", "load")
        }
    }

    /**
     * Loads a sound. This API uses an asynchronous callback to return the result.
     *
     * This API uses an asynchronous callback to obtain the resource ID. For the input parameters, resource
     * information can be passed in manually or acquired automatically by reading the application's built-in
     * resources.
     *
     * @param { Int32 } fd - Resource handle, which is obtained by calling resourceManager.getRawFd.
     * @param { Int64 } offset - Resource offset, which needs to be entered based on the preset resource
     *     information. An invalid value causes a failure to parse audio and video resources.
     * @param { Int64 } length - Resource length, which needs to be entered based on the preset resource
     *     information. An invalid value causes a failure to parse audio and video resources.
     * @param { AsyncCallback<Int32> } callback - Callback used to return the sound ID. A valid value must
     *     be greater than 0.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func load(fd: Int32, offset: Int64, length: Int64, callback: AsyncCallback<Int32>): Unit {
        spawn {
            var errCode: Int32 = 0
            let soundId = unsafe { FfiSoundPoolLoad(soundPoolImpl.id, fd, offset, length, inout errCode) }
            invokeAsyncCallbackData(callback, errCode, soundId, "SoundPool", "load")
        }
    }

    /**
     * Plays a sound and obtains the stream ID. This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } soundID - Sound ID, which is obtained by calling **load()**.
     * @param { AsyncCallback<Int32> } callback - Callback used to return the stream ID. A valid value
     *     must be greater than 0.
     * @param { ?PlayParameters } [params] - Playback parameters.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func play(soundID: Int32, callback: AsyncCallback<Int32>, params!: ?PlayParameters = None): Unit {
        spawn {
            var errCode: Int32 = 0
            let streamId = match (params) {
                case Some(p) => unsafe { FfiSoundPoolPlayParam(soundPoolImpl.id, soundID, CPlayParameters(p), inout errCode) }
                case None => unsafe { FfiSoundPoolPlay(soundPoolImpl.id, soundID, inout errCode) }
            }
            invokeAsyncCallbackData(callback, errCode, streamId, "SoundPool", "play")
        }
    }

    /**
     * Stops audio playback. This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } streamID - Audio stream ID, which is obtained by calling **play()**.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func stop(streamID: Int32, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiSoundPoolStop(soundPoolImpl.id, streamID) }
            invokeAsyncCallbackUnit(callback, errCode, "SoundPool", "stop")
        }
    }

    /**
     * Sets the loop mode. This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } streamID - Audio stream ID, which is obtained by calling **play()**.
     * @param { Int32 } loop - Number of loops. If this parameter is set to a value greater than or equal
     *     to 0, the number of times the content is actually played is the value of **loop** plus 1.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func setLoop(streamID: Int32, loop: Int32, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiSoundPoolSetLoop(soundPoolImpl.id, streamID, loop) }
            invokeAsyncCallbackUnit(callback, errCode, "SoundPool", "setLoop")
        }
    }

    /**
     * Sets the priority for an audio stream. This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } streamID - Audio stream ID, which is obtained by calling **play()**.
     * @param { Int32 } priority - Priority. The value **0** means the lowest priority. The value is an
     *     integer greater than or equal to 0.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func setPriority(streamID: Int32, priority: Int32, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiSoundPoolSetPriority(soundPoolImpl.id, streamID, priority) }
            invokeAsyncCallbackUnit(callback, errCode, "SoundPool", "setPriority")
        }
    }

    /**
     * Sets the volume for an audio stream. This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } streamID - Audio stream ID, which is obtained by calling **play()**.
     * @param { Float32 } leftVolume - Volume of the left channel. The value range is [0.0, 1.0].
     * @param { Float32 } rightVolume - Volume of the right channel. The value range is [0.0, 1.0].
     *     Currently, setting the volume for the right channel does not take effect. The volume set for the
     *     left channel is used.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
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
        spawn {
            let errCode = unsafe { FfiSoundPoolSetVolume(soundPoolImpl.id, streamID, leftVolume, rightVolume) }
            invokeAsyncCallbackUnit(callback, errCode, "SoundPool", "setVolume")
        }
    }

    /**
     * Unloads a sound. This API uses an asynchronous callback to return the result.
     *
     * @param { Int32 } soundID - Sound ID, which is obtained by calling **load()**.
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400102 - Operation not allowed. Return by callback.
     * @throws { BusinessException } 5400103 - IO error. Return by callback.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func unload(soundID: Int32, callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiSoundPoolUnload(soundPoolImpl.id, soundID) }
            invokeAsyncCallbackUnit(callback, errCode, "SoundPool", "unload")
        }
    }

    /**
     * Releases a SoundPool instance. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result.
     * @throws { BusinessException } 5400105 - Service died. Return by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        spawn {
            let errCode = unsafe { FfiSoundPoolRelease(soundPoolImpl.id) }
            invokeAsyncCallbackUnit(callback, errCode, "SoundPool", "release")
        }
    }

    /**
     * Subscribes to events indicating that a sound finishes loading. This event is triggered when a sound
     * is loaded.
     *
     * @param { Callback1Argument<Int32> } callback - Callback used to return the ID of the resource that has been
     *     loaded.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func onLoadComplete(callback: Callback1Argument<Int32>): Unit {
        synchronized(soundPoolImpl.loadCompleteMutex_) {
            if (let Some((registered, _)) <- soundPoolImpl.loadCompleteCb_) {
                if (refEq(registered, callback)) {
                    AV_PLAYER_LOG.info("SoundPool onLoadComplete: The callback is already registered")
                    return
                }
            }
            unsafe {
                let wrapper = {soundId: Int32 => callback.invoke(None, soundId)}
                let lambdaData = Callback1Param<Int32, Unit>(wrapper)
                FfiSoundPoolOnLoadCompleted(soundPoolImpl.id, lambdaData.getID())
                soundPoolImpl.loadCompleteCb_ = (callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to events indicating that a sound finishes playing.
     *
     * @param { Callback0Argument } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func onPlayFinished(callback: Callback0Argument): Unit {
        synchronized(soundPoolImpl.playFinishedMutex_) {
            if (let Some((registered, _)) <- soundPoolImpl.playFinishedCb_) {
                if (refEq(registered, callback)) {
                    AV_PLAYER_LOG.info("SoundPool onPlayFinished: The callback is already registered")
                    return
                }
            }
            unsafe {
                let wrapper = { => callback.invoke(None)}
                let lambdaData = Callback0Param<Unit>(wrapper)
                FfiSoundPoolOnPlayFinished(soundPoolImpl.id, lambdaData.getID())
                soundPoolImpl.playFinishedCb_ = (callback, lambdaData.getID())
            }
        }
    }

    /**
     * Subscribes to SoundPool errors. This event is used only for error prompt.
     *
     * @param { Callback0Argument } callback - Callback invoked when the event is triggered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func onError(callback: Callback0Argument): Unit {
        synchronized(soundPoolImpl.errorMutex_) {
            if (let Some((registered, _)) <- soundPoolImpl.errorCb_) {
                if (refEq(registered, callback)) {
                    AV_PLAYER_LOG.info("SoundPool onError: The callback is already registered")
                    return
                }
            }
            unsafe {
                // C++ never frees msg: copy to String, then free it here; the code travels with the event (ExtAPI9)
                let wrapper = {value: CJException =>
                    let msg = value.msg.toString()
                    AV_PLAYER_LOG.error("SoundPool onError: ${value.code}, ${msg}")
                    if (!value.msg.isNull()) {
                        LibC.free(value.msg)
                    }
                    callback.invoke(Some(BusinessException(value.code, msg)))}
                let lambdaData = Callback1Param<CJException, Unit>(wrapper)
                FfiSoundPoolOnError(soundPoolImpl.id, lambdaData.getID())
                soundPoolImpl.errorCb_ = (callback, lambdaData.getID())
            }
        }
    }

    /**
     * Unsubscribes from events indicating that a sound finishes loading.
     * All callbacks registered for the **loadComplete** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func offLoadComplete(): Unit {
        synchronized(soundPoolImpl.loadCompleteMutex_) {
            if (let Some(_) <- soundPoolImpl.loadCompleteCb_) {
                unsafe { FfiSoundPoolOff(soundPoolImpl.id, SOUNDPOOL_EVENT_LOAD_COMPLETED) }
                soundPoolImpl.loadCompleteCb_ = None
            } else {
                AV_PLAYER_LOG.info("SoundPool offLoadComplete: The event is not registered")
            }
        }
    }

    /**
     * Unsubscribes from events indicating that a sound finishes playing.
     * All callbacks registered for the **playFinished** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func offPlayFinished(): Unit {
        synchronized(soundPoolImpl.playFinishedMutex_) {
            if (let Some(_) <- soundPoolImpl.playFinishedCb_) {
                unsafe { FfiSoundPoolOff(soundPoolImpl.id, SOUNDPOOL_EVENT_PLAY_FINISHED) }
                soundPoolImpl.playFinishedCb_ = None
            } else {
                AV_PLAYER_LOG.info("SoundPool offPlayFinished: The event is not registered")
            }
        }
    }

    /**
     * Unsubscribes from SoundPool errors. After the unsubscription,
     * your application can no longer receive SoundPool errors.
     * All callbacks registered for the **error** event will be unregistered.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.SoundPool"
    ]
    public func offError(): Unit {
        synchronized(soundPoolImpl.errorMutex_) {
            if (let Some(_) <- soundPoolImpl.errorCb_) {
                unsafe { FfiSoundPoolOff(soundPoolImpl.id, SOUNDPOOL_EVENT_ERROR) }
                soundPoolImpl.errorCb_ = None
            } else {
                AV_PLAYER_LOG.info("SoundPool offError: The event is not registered")
            }
        }
    }
}

/**
 * Creates a SoundPool instance. This API uses an asynchronous callback to return the result.
 *
 * @param { Int32 } maxStreams - Maximum number of streams that can be played by the SoundPool instance.
 *     The value is an integer ranging from 1 to 32.
 * @param { AudioRendererInfo } audioRenderInfo - Audio renderer parameters. When the **usage** parameter
 *     in **audioRenderInfo** is set to **StreamUsageUnknown**, **StreamUsageMusic**, **StreamUsageMovie**,
 *     or **StreamUsageAudiobook**, the SoundPool uses the audio mixing mode when playing a short sound,
 *     without interrupting the playback of other audios.
 * @param { AsyncCallback<SoundPool> } callback - Callback used to return the result. If the operation is
 * successful, a SoundPool instance is returned; otherwise, **null** is returned. The instance is used
 * for loading and playback.
 * @throws { BusinessException } 5400101 - No memory. Return by callback.
 */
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
    spawn { =>
        var errCode: Int32 = 0
        let id = unsafe {
            FfiSoundPoolCreateSoundPool(maxStreams,
                CAudioRendererInfo(audioRenderInfo.usage.getValue(), audioRenderInfo.rendererFlags), inout errCode)
        }
        if (errCode != SUCCESS_CODE || id <= 0) {
            let finalCode = if (errCode != SUCCESS_CODE) {
                errCode
            } else {
                MEDIA_MEMORY_ERROR
            }
            let errorCode = codeTransform(finalCode)
            AV_PLAYER_LOG.error("SoundPool createSoundPool failed: ${getErrorMsg(errorCode)}")
            callback(Some(BusinessException(errorCode, getErrorMsg(errorCode))), None)
            return
        }
        callback(None, Some(SoundPool(id)))
    }
}
