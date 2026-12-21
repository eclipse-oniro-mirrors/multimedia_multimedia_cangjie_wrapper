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

// FFI 声明层：@C struct 镜像 + foreign func 声明 + 枚举/字符串转换 helper。
// 镜像基准：player_framework/frameworks/cj/{avplayer,avrecorder,soundpool,avtranscoder,metadatahelper}
// 注意：AVImageGenerator 的 5 个 foreign 声明保留在 avimage_generator.cj 内联，勿在此重复声明。

package ohos.multimedia.media

import ohos.ffi.{CArrI32, cArr2cjArr}
import ohos.multimedia.audio.{AudioCapturerChangeInfo, AudioDeviceDescriptor,
    AudioStreamDeviceChangeInfo}

import std.collection.{HashMap, ArrayList}

const MEDIA_UNSUPPORTED_FORMAT: Int32 = 5400106
const INVALID_INT: Int32 = -1

// AVRecorder On/Off 事件 type（cj_avrecorder_callback.h:38-40）
internal const RECORDER_EVENT_STATE_CHANGE: Int32 = 1
internal const RECORDER_EVENT_ERROR: Int32 = 2
internal const RECORDER_EVENT_AUDIO_CAPTURE_CHANGE: Int32 = 3

// SoundPool Off 事件 type（cj_soundpool_callback.h:31-33）
internal const SOUNDPOOL_EVENT_LOAD_COMPLETED: Int8 = 0
internal const SOUNDPOOL_EVENT_PLAY_FINISHED: Int8 = 1
internal const SOUNDPOOL_EVENT_ERROR: Int8 = 2

// ============================================================================
// 一、通用 helper
// ============================================================================

// 表示 C 侧 NULL 字符串（C++ 以 nullptr 表达"未设置"）
internal func nullCString(): CString {
    unsafe { CString(CPointer<UInt8>()) }
}

// 仓颉可选字符串 -> C 字符串（None -> nullptr；调用方负责 LibC.free）
internal func optStringToC(value: ?String): CString {
    match (value) {
        case Some(v) => unsafe { LibC.mallocCString(v) }
        case None => nullCString()
    }
}

// C 字符串 -> 仓颉可选字符串（nullptr -> None；非 null 由调用方负责 LibC.free）
internal func cStringToOpt(value: CString): ?String {
    if (value.isNull()) {
        return None<String>
    }
    Some(value.toString())
}

// ============================================================================
// 二、audio 事件对象转换：audio 包对事件类仅开放 protected 构造——protected 对
// ohos.* 同模块的包可见（应用模块编译期拒绝），不进 audio 对外 API 面；枚举解析由
// audio 包在 protected 构造内完成。media 与 audio 同属 ohos.* 模块，直接构造。
// ============================================================================

internal func cStrToStr(value: CString): String {
    match (cStringToOpt(value)) {
        case Some(s) => s
        case None => ""
    }
}

// C 镜像（CFFI 出参/回调参数）→ audio 事件对象；只读转换，C 内存由 C++ 侧或 free() 释放
internal func cDeviceDescriptorToAudio(c: CDeviceDescriptor): AudioDeviceDescriptor {
    var sampleRates: Array<Int32> = Array<Int32>()
    var channelCounts: Array<Int32> = Array<Int32>()
    var channelMasks: Array<Int32> = Array<Int32>()
    var encodingTypes: ?Array<Int32> = None
    unsafe {
        sampleRates = cArr2cjArr<Int32, Int32>(c.sampleRates.size, c.sampleRates.head, {i => i})
        channelCounts = cArr2cjArr<Int32, Int32>(c.channelCounts.size, c.channelCounts.head, {i => i})
        channelMasks = cArr2cjArr<Int32, Int32>(c.channelMasks.size, c.channelMasks.head, {i => i})
        if (c.encodingTypes.hasValue && c.encodingTypes.arr.head.isNotNull()) {
            encodingTypes = Some(cArr2cjArr<Int32, Int32>(c.encodingTypes.arr.size,
                c.encodingTypes.arr.head, {i => i}))
        }
    }
    return AudioDeviceDescriptor(c.deviceType, c.deviceRole, c.id, cStrToStr(c.name),
        cStrToStr(c.address), sampleRates, channelCounts, channelMasks, cStrToStr(c.displayName),
        encodingTypes)
}

internal func cAudioStreamDeviceChangeInfoToAudio(c: CAudioStreamDeviceChangeInfo): AudioStreamDeviceChangeInfo {
    var devices: Array<AudioDeviceDescriptor> = Array<AudioDeviceDescriptor>()
    unsafe {
        devices = cArr2cjArr<CDeviceDescriptor, AudioDeviceDescriptor>(c.deviceDescriptors.size,
            c.deviceDescriptors.head, {d => cDeviceDescriptorToAudio(d)})
    }
    return AudioStreamDeviceChangeInfo(devices, c.changeReason)
}

internal func cAudioCapturerChangeInfoToAudio(c: CAudioCapturerChangeInfo): AudioCapturerChangeInfo {
    var devices: Array<AudioDeviceDescriptor> = Array<AudioDeviceDescriptor>()
    unsafe {
        devices = cArr2cjArr<CDeviceDescriptor, AudioDeviceDescriptor>(c.deviceDescriptors.size,
            c.deviceDescriptors.head, {d => cDeviceDescriptorToAudio(d)})
    }
    return AudioCapturerChangeInfo(c.streamId, c.audioCapturerInfo.source,
        c.audioCapturerInfo.capturerFlags, devices, Some(c.muted))
}

// ContainerFormatType / CodecMimeType：C++ 侧为字符串（char*），按 ArkTS 字面量互转




// AVPlayerState / AVRecorderState：C++ GetState/onStateChange 返回 ArkTS 字面量字符串


// ============================================================================
// 三、@C struct 镜像（字段与 C++ 头文件逐一对应）
// ============================================================================

@C
protected struct CAVFileDescriptor {
    private var fd_: Int32
    private var offset_: Int64
    private var length_: Int64

    protected init(fileDescriptor: AVFileDescriptor) {
        this(fileDescriptor.fd, fileDescriptor.offset, fileDescriptor.length)
    }

    init(fd: Int32, offset: Int64, length: Int64) {
        fd_ = fd
        offset_ = offset
        length_ = length
    }

    protected func toCJObject(): AVFileDescriptor {
        AVFileDescriptor(fd_, offset: offset_, length: length_)
    }
}

@C
protected struct CPixelMapParams {
    protected var width_: Int32
    protected var height_: Int32

    protected init(param: PixelMapParams) {
        this(param.width, param.height)
    }

    protected init(width: Int32, height: Int32) {
        width_ = width
        height_ = height
    }
}

// ---- AVPlayer ----

// cj_avplayer_utils.h: CAVDataSrcDescriptor（callback 字段 = 回调 FFIData id）
@C
protected struct CAVDataSrcDescriptor {
    CAVDataSrcDescriptor(
        let fileSize: Int64,
        let callback: Int64
    ) {}

    init() {
        this.fileSize = 0
        this.callback = 0
    }
}

// cj_avplayer_utils.h: CPlayStrategy（?UInt32 None->0；?MediaType None->-1；?String None->nullptr）
@C
protected struct CPlayStrategy {
    CPlayStrategy(
        let preferredWidth: UInt32,
        let preferredHeight: UInt32,
        let preferredBufferDuration: UInt32,
        let preferredHdr: Bool,
        let mutedMediaType: Int32,
        let preferredAudioLanguage: CString,
        let preferredSubtitleLanguage: CString
    ) {}

    init() {
        this.preferredWidth = 0
        this.preferredHeight = 0
        this.preferredBufferDuration = 0
        this.preferredHdr = false
        this.mutedMediaType = INVALID_INT
        this.preferredAudioLanguage = nullCString()
        this.preferredSubtitleLanguage = nullCString()
    }

    init(strategy: PlaybackStrategy) {
        this.preferredWidth = UInt32(strategy.preferredWidth ?? 0)
        this.preferredHeight = UInt32(strategy.preferredHeight ?? 0)
        this.preferredBufferDuration = UInt32(strategy.preferredBufferDuration ?? 0)
        this.preferredHdr = strategy.preferredHdr ?? false
        this.mutedMediaType = match (strategy.mutedMediaType) {
            case Some(t) => MediaType.value(t)
            case None => INVALID_INT
        }
        this.preferredAudioLanguage = optStringToC(strategy.preferredAudioLanguage)
        this.preferredSubtitleLanguage = optStringToC(strategy.preferredSubtitleLanguage)
    }

    // 出站结构（C++ 读取后），调用方在 FFI 调用完成后释放
    func free(): Unit {
        unsafe {
            if (!preferredAudioLanguage.isNull()) {
                LibC.free(preferredAudioLanguage)
            }
            if (!preferredSubtitleLanguage.isNull()) {
                LibC.free(preferredSubtitleLanguage)
            }
        }
    }
}

// cj_avplayer_utils.h: CSubtitleInfo
@C
protected struct CSubtitleInfo {
    CSubtitleInfo(
        let text: CString,
        let startTime: Int32,
        let duration: Int32
    ) {}

    init(info: SubtitleInfo) {
        this.text = optStringToC(info.text)
        this.startTime = info.startTime ?? 0
        this.duration = info.duration ?? 0
    }

    // 入站只读转换（onSubtitleUpdate 方向）：C++ 适配层在调用后 free(info.text)，此处不得释放
    func toSubtitleInfo(): SubtitleInfo {
        let result = SubtitleInfo()
        result.text = cStringToOpt(text)
        result.startTime = startTime
        result.duration = duration
        return result
    }
}

// cj_avplayer_utils.h: CValueType（平面结构，按 key 语义读取对应字段）
@C
protected struct CValueType {
    CValueType(
        let number: Int32,
        let dou: Float64,
        let str: CString
    ) {}

    init() {
        this.number = 0
        this.dou = 0.0
        this.str = nullCString()
    }
}

// cj_avplayer_utils.h: CMediaDescription（key: char*[]，value: CValueType[]，各 size 个）
// key→ValueType 语义对照 C++ GetPlayer* 系列：frame_rate->DOUBLE；codec_mime/language/track_name/hdr_type->STRING；其余->INT
// CValueType 槽位值按 key 分派转换（str 为 null 返回 None，key 不入 map）——
// 供 CMediaDescription.toMap/toMapRead 复用，避免循环体内再嵌套导致深度超限
internal func cMediaValueToValueType(keyStr: String, v: CValueType): ?ValueType {
    match (keyStr) {
        case "frame_rate" => Some(ValueType.DOUBLE(v.dou))
        case "codec_mime" | "language" | "track_name" | "hdr_type" =>
            if (!v.str.isNull()) {
                Some(ValueType.STRING(v.str.toString()))
            } else {
                None<ValueType>
            }
        case _ => Some(ValueType.INT(v.number))
    }
}

@C
protected struct CMediaDescription {
    CMediaDescription(
        let key: CPointer<CString>,
        let value: CPointer<CValueType>,
        let size: Int64
    ) {}

    init() {
        this.key = CPointer()
        this.value = CPointer()
        this.size = 0
    }

    // 入站转换（消费式，用于 FFI 返回方向：C++ malloc 后无人释放，本函数释放全部内存），转换后结构不可再用
    func toMap(): HashMap<String, ValueType> {
        let result: HashMap<String, ValueType> = HashMap<String, ValueType>()
        unsafe {
            if (key.isNull() || value.isNull()) {
                return result
            }
            for (i in 0..size) {
                let k = key.read(i)
                let v = value.read(i)
                if (k.isNull()) {
                    continue
                }
                let keyStr = k.toString()
                let val = cMediaValueToValueType(keyStr, v)
                if (val.isSome()) {
                    result[keyStr] = val.getOrThrow()
                }
                LibC.free(k)
                if (!v.str.isNull()) {
                    LibC.free(v.str)
                }
            }
            LibC.free<CString>(key)
            LibC.free<CValueType>(value)
        }
        return result
    }

    // 入站只读转换（用于回调方向：C++ 适配层在调用后 FreeCArrCMediaDescription，此处不得释放）
    func toMapRead(): HashMap<String, ValueType> {
        let result: HashMap<String, ValueType> = HashMap<String, ValueType>()
        unsafe {
            if (key.isNull() || value.isNull()) {
                return result
            }
            for (i in 0..size) {
                let k = key.read(i)
                let v = value.read(i)
                if (k.isNull()) {
                    continue
                }
                let keyStr = k.toString()
                let val = cMediaValueToValueType(keyStr, v)
                if (val.isSome()) {
                    result[keyStr] = val.getOrThrow()
                }
            }
        }
        return result
    }

    // 入站释放（未走 toMap 时使用）
    func free(): Unit {
        unsafe {
            if (key.isNull() || value.isNull()) {
                return
            }
            for (i in 0..size) {
                let k = key.read(i)
                if (!k.isNull()) {
                    LibC.free(k)
                }
                let v = value.read(i)
                if (!v.str.isNull()) {
                    LibC.free(v.str)
                }
            }
            LibC.free<CString>(key)
            LibC.free<CValueType>(value)
        }
    }
}

// cj_avplayer_utils.h: CArrCMediaDescription
@C
protected struct CArrCMediaDescription {
    CArrCMediaDescription(
        let head: CPointer<CMediaDescription>,
        let size: Int64
    ) {}

    init() {
        this.head = CPointer()
        this.size = 0
    }

    // 入站转换（消费式，用于 FFI 返回方向）：逐元素 toMap 并释放 head 数组，转换后结构不可再用
    func toMaps(): Array<HashMap<String, ValueType>> {
        let result = ArrayList<HashMap<String, ValueType>>()
        unsafe {
            if (!head.isNull()) {
                for (i in 0..size) {
                    result.add(head.read(i).toMap())
                }
                LibC.free<CMediaDescription>(head)
            }
        }
        return result.toArray()
    }

    // 入站只读转换（用于 onTrackInfoUpdate 回调方向：C++ 适配层随后 FreeCArrCMediaDescription）
    func toMapsRead(): Array<HashMap<String, ValueType>> {
        let result = ArrayList<HashMap<String, ValueType>>()
        unsafe {
            if (!head.isNull()) {
                for (i in 0..size) {
                    result.add(head.read(i).toMapRead())
                }
            }
        }
        return result.toArray()
    }

    // 入站释放
    func free(): Unit {
        unsafe {
            if (head.isNull()) {
                return
            }
            for (i in 0..size) {
                head.read(i).free()
            }
            LibC.free<CMediaDescription>(head)
        }
    }
}

// cj_avplayer_utils.h: CArrFloat（onAmplitudeUpdate）
@C
protected struct CArrCFloat {
    CArrCFloat(
        let head: CPointer<Float32>,
        let size: Int64
    ) {}

    init() {
        this.head = CPointer()
        this.size = 0
    }

    func toFloatArray(): Array<Float32> {
        if (head.isNull()) {
            return Array<Float32>()
        }
        Array<Float32>(size, {i => unsafe { head.read(i) }})
    }

    func free(): Unit {
        unsafe {
            if (!head.isNull()) {
                LibC.free<Float32>(head)
            }
        }
    }
}

// cj_avplayer_utils.h: CPlaybackInfo / CArrCPlaybackInfo（getPlaybackInfo，key 0~4）
// 槽位内单值读取并入 result（读取后释放 malloc 的单值；空槽位跳过）——
// 从 toPlaybackInfo 循环体拆出，避免深度超限
internal func putServerIpSlot(value: CPointer<Unit>, result: HashMap<PlaybackInfoKey, ValueType>): Unit {
    unsafe {
        let strPtr = CPointer<CString>(value)
        if (strPtr.isNull()) {
            return
        }
        let v = strPtr.read()
        LibC.free<CString>(strPtr)
        if (!v.isNull()) {
            result[PlaybackInfoKey.ServerIpAddress] = ValueType.STRING(v.toString())
            LibC.free(v)
        }
    }
}

internal func putInt64Slot(value: CPointer<Unit>, key: PlaybackInfoKey,
    result: HashMap<PlaybackInfoKey, ValueType>): Unit {
    unsafe {
        let v = CPointer<Int64>(value)
        if (!v.isNull()) {
            result[key] = ValueType.INT64(v.read())
            LibC.free<Int64>(v)
        }
    }
}

internal func putInt32Slot(value: CPointer<Unit>, key: PlaybackInfoKey,
    result: HashMap<PlaybackInfoKey, ValueType>): Unit {
    unsafe {
        let v = CPointer<Int32>(value)
        if (!v.isNull()) {
            result[key] = ValueType.INT(v.read())
            LibC.free<Int32>(v)
        }
    }
}

// 单条 CPlaybackInfo 并入 result（消费式：读取后释放槽位内 malloc 的值；key 0~4 之外忽略）
internal func putCPlaybackInfo(info: CPlaybackInfo, result: HashMap<PlaybackInfoKey, ValueType>): Unit {
    let value = info.value
    match (info.key) {
        case 0 => putServerIpSlot(value, result)    // ServerIpAddress（槽位内为 char*）
        case 1 => putInt64Slot(value, PlaybackInfoKey.AvgDownloadRate, result)
        case 2 => putInt64Slot(value, PlaybackInfoKey.DownloadRate, result)
        case 3 => putInt32Slot(value, PlaybackInfoKey.IsDownloading, result)
        case 4 => putInt64Slot(value, PlaybackInfoKey.BufferDuration, result)
        case _ => ()
    }
}

@C
protected struct CPlaybackInfo {
    CPlaybackInfo(
        let key: Int32,
        let value: CPointer<Unit>    // void*，按 key 指向 malloc 的单值（char*/int64/int32）
    ) {}
}

@C
protected struct CArrCPlaybackInfo {
    CArrCPlaybackInfo(
        let infos: CPointer<CPlaybackInfo>,
        let size: Int64
    ) {}

    init() {
        this.infos = CPointer()
        this.size = 0
    }

    // 入站转换：拆包为 PlaybackInfo（HashMap<PlaybackInfoKey, ValueType>），并释放全部 value 与数组
    // 每个分支恰好释放一次：先释放槽位内字符串（仅 key=0），再释放槽位本身
    func toPlaybackInfo(): HashMap<PlaybackInfoKey, ValueType> {
        let result: HashMap<PlaybackInfoKey, ValueType> = HashMap<PlaybackInfoKey, ValueType>()
        if (infos.isNull()) {
            return result
        }
        unsafe {
            for (i in 0..size) {
                putCPlaybackInfo(infos.read(i), result)
            }
            LibC.free<CPlaybackInfo>(infos)
        }
        return result
    }
}

// ---- SoundPool ----

// cj_soundpool.h: CPlayParameters（仓颉 5 字段，其余取 C++ 默认：pitch=1.0, parallelPlayFlag=false, cacheDir=nullptr）
@C
protected struct CPlayParameters {
    CPlayParameters(
        let loop: Int32,
        let rate: Int32,
        let leftVolume: Float32,
        let rightVolume: Float32,
        let pitch: Float32,
        let priority: Int32,
        let parallelPlayFlag: Bool,
        let cacheDir: CString
    ) {}

    init() {
        this.loop = 0
        this.rate = 0
        this.leftVolume = 1.0
        this.rightVolume = 1.0
        this.pitch = 1.0
        this.priority = 0
        this.parallelPlayFlag = false
        this.cacheDir = nullCString()
    }

    init(params: PlayParameters) {
        this.loop = params.loop
        this.rate = params.rate.getValue()
        this.leftVolume = params.leftVolume
        this.rightVolume = params.rightVolume
        this.pitch = 1.0
        this.priority = params.priority
        this.parallelPlayFlag = false
        this.cacheDir = nullCString()
    }
}

// ---- AVRecorder ----

// avrecorder_common.h: CRange（字段名 minVal/maxVal ↔ 仓颉 min/max）
@C
protected struct CRange {
    CRange(
        let minVal: Int32,
        let maxVal: Int32
    ) {}

    init() {
        this.minVal = 0
        this.maxVal = 0
    }

    // C++ 未设置约定：min/max 均 <= 0 视为未提供
    func toOptRange(): ?EncoderInfoRange {
        if (minVal <= 0 && maxVal <= 0) {
            return None<EncoderInfoRange>
        }
        let result = EncoderInfoRange()
        result.min = minVal
        result.max = maxVal
        return Some(result)
    }
}

// avrecorder_common.h: CErrorInfo（onError 回调入参；C++ 适配层在调用后 free(msg)，仓颉只读）
@C
protected struct CErrorInfo {
    CErrorInfo(
        let code: Int32,
        let msg: CString
    ) {}
}

// avrecorder_common.h: CStateChangeHandler（onStateChange 回调入参；C++ 适配层在调用后 free(state)，仓颉只读）
@C
protected struct CStateChangeHandler {
    CStateChangeHandler(
        let state: CString,
        let reason: Int32
    ) {}
}

// cj_soundpool_callback.h: CJException（onError 回调入参；C++ 侧 MallocCString 后未释放，仓颉读取后 free 防泄漏）
@C
protected struct CJException {
    CJException(
        let code: Int32,
        let msg: CString
    ) {}
}

// avrecorder_common.h: CLocation
@C
protected struct CLocation {
    CLocation(
        let latitude: Float64,
        let longitude: Float64,
        let isValid: Bool
    ) {}

    init() {
        this.latitude = 0.0
        this.longitude = 0.0
        this.isValid = false
    }

    init(location: Location) {
        this.latitude = location.latitude
        this.longitude = location.longitude
        this.isValid = true
    }
}

// avrecorder_common.h: CAVRecorderProfile（fileFormat/audioCodec/videoCodec 为字符串字段）
// ?Int32 未设置 -> -1（对应 C++ INVALID_RECORDER_VALUE）
@C
protected struct CAVRecorderProfile {
    CAVRecorderProfile(
        let fileFormat: CString,
        let audioBitrate: Int32,
        let audioChannels: Int32,
        let audioCodec: CString,
        let audioSampleRate: Int32,
        let videoBitrate: Int32,
        let videoCodec: CString,
        let videoFrameWidth: Int32,
        let videoFrameHeight: Int32,
        let videoFrameRate: Int32,
        let isHdr: Bool,
        let enableTemporalScale: Bool
    ) {}

    init() {
        this.fileFormat = nullCString()
        this.audioBitrate = INVALID_INT
        this.audioChannels = INVALID_INT
        this.audioCodec = nullCString()
        this.audioSampleRate = INVALID_INT
        this.videoBitrate = INVALID_INT
        this.videoCodec = nullCString()
        this.videoFrameWidth = INVALID_INT
        this.videoFrameHeight = INVALID_INT
        this.videoFrameRate = INVALID_INT
        this.isHdr = false
        this.enableTemporalScale = false
    }

    init(profile: AVRecorderProfile) {
        this.fileFormat = unsafe { LibC.mallocCString(ContainerFormatType.stringValue(profile.fileFormat)) }
        this.audioBitrate = profile.audioBitrate ?? INVALID_INT
        this.audioChannels = profile.audioChannels ?? INVALID_INT
        this.audioCodec = match (profile.audioCodec) {
            case Some(c) => unsafe { LibC.mallocCString(CodecMimeType.stringValue(c)) }
            case None => nullCString()
        }
        this.audioSampleRate = profile.audioSampleRate ?? INVALID_INT
        this.videoBitrate = profile.videoBitrate ?? INVALID_INT
        this.videoCodec = match (profile.videoCodec) {
            case Some(c) => unsafe { LibC.mallocCString(CodecMimeType.stringValue(c)) }
            case None => nullCString()
        }
        this.videoFrameWidth = profile.videoFrameWidth ?? INVALID_INT
        this.videoFrameHeight = profile.videoFrameHeight ?? INVALID_INT
        this.videoFrameRate = profile.videoFrameRate ?? INVALID_INT
        this.isHdr = profile.isHdr ?? false
        this.enableTemporalScale = profile.enableTemporalScale ?? false
    }

    func free(): Unit {
        unsafe {
            if (!fileFormat.isNull()) {
                LibC.free(fileFormat)
            }
            if (!audioCodec.isNull()) {
                LibC.free(audioCodec)
            }
            if (!videoCodec.isNull()) {
                LibC.free(videoCodec)
            }
        }
    }

    // 入站转换 + 释放（getAVRecorderConfig 方向）
    func toCJProfile(): AVRecorderProfile {
        let result = AVRecorderProfile()
        if (!fileFormat.isNull()) {
            result.fileFormat = ContainerFormatType.parse(fileFormat.toString())
        }
        if (audioBitrate != INVALID_INT) {
            result.audioBitrate = audioBitrate
        }
        if (audioChannels != INVALID_INT) {
            result.audioChannels = audioChannels
        }
        if (!audioCodec.isNull()) {
            result.audioCodec = CodecMimeType.parse(audioCodec.toString())
        }
        if (audioSampleRate != INVALID_INT) {
            result.audioSampleRate = audioSampleRate
        }
        if (videoBitrate != INVALID_INT) {
            result.videoBitrate = videoBitrate
        }
        if (!videoCodec.isNull()) {
            result.videoCodec = CodecMimeType.parse(videoCodec.toString())
        }
        if (videoFrameWidth != INVALID_INT) {
            result.videoFrameWidth = videoFrameWidth
        }
        if (videoFrameHeight != INVALID_INT) {
            result.videoFrameHeight = videoFrameHeight
        }
        if (videoFrameRate != INVALID_INT) {
            result.videoFrameRate = videoFrameRate
        }
        result.isHdr = isHdr
        result.enableTemporalScale = enableTemporalScale
        free()
        return result
    }
}

// avrecorder_common.h: CHashStrStrPair / CHashStrStrArr（AVMetadata.customInfo）
@C
protected struct CHashStrStrPair {
    CHashStrStrPair(
        let key: CString,
        let value: CString
    ) {}
}

@C
protected struct CHashStrStrArr {
    CHashStrStrArr(
        let headers: CPointer<CHashStrStrPair>,
        let size: Int64
    ) {}

    init() {
        this.headers = CPointer()
        this.size = 0
    }

    init(map: HashMap<String, String>) {
        let count = Int64(map.size)
        if (count == 0) {
            this.headers = CPointer()
            this.size = 0
            return
        }
        let arr = unsafe { LibC.malloc<CHashStrStrPair>(count: count) }
        var index: Int64 = 0
        for ((k, v) in map) {
            let pair = CHashStrStrPair(unsafe { LibC.mallocCString(k) }, unsafe { LibC.mallocCString(v) })
            unsafe { arr.write(index, pair) }
            index += 1
        }
        this.headers = arr
        this.size = count
    }

    // 入站转换 + 释放（C++ malloc 的 key/value 由本函数释放）
    func toHashMap(): HashMap<String, String> {
        let result = HashMap<String, String>()
        unsafe {
            if (headers.isNull()) {
                return result
            }
            for (i in 0..size) {
                let pair = headers.read(i)
                if (!pair.key.isNull() && !pair.value.isNull()) {
                    result[pair.key.toString()] = pair.value.toString()
                }
                if (!pair.key.isNull()) {
                    LibC.free(pair.key)
                }
                if (!pair.value.isNull()) {
                    LibC.free(pair.value)
                }
            }
            LibC.free<CHashStrStrPair>(headers)
        }
        return result
    }

    // 出站释放
    func free(): Unit {
        unsafe {
            if (headers.isNull()) {
                return
            }
            for (i in 0..size) {
                let pair = headers.read(i)
                if (!pair.key.isNull()) {
                    LibC.free(pair.key)
                }
                if (!pair.value.isNull()) {
                    LibC.free(pair.value)
                }
            }
            LibC.free<CHashStrStrPair>(headers)
        }
    }
}

// avrecorder_common.h: CAVMetadata（注意：与 metadatahelper 的 CAVMetadata 布局不同）
// 注意：C++ videoWeight ↔ 仓颉 videoWidth；?String None -> nullptr；?HdrType None -> -1
@C
protected struct CAVMetadata {
    CAVMetadata(
        let album: CString,
        let albumArtist: CString,
        let artist: CString,
        let author: CString,
        let dateTime: CString,
        let dateTimeFormat: CString,
        let composer: CString,
        let duration: CString,
        let genre: CString,
        let hasAudio: CString,
        let hasVideo: CString,
        let mimeType: CString,
        let trackCount: CString,
        let sampleRate: CString,
        let title: CString,
        let videoHeight: CString,
        let videoWeight: CString,
        let videoOrientation: CString,
        let hdrType: Int32,
        let location: CLocation,
        let customInfo: CHashStrStrArr,
        let isValid: Bool
    ) {}

    init() {
        this.album = nullCString()
        this.albumArtist = nullCString()
        this.artist = nullCString()
        this.author = nullCString()
        this.dateTime = nullCString()
        this.dateTimeFormat = nullCString()
        this.composer = nullCString()
        this.duration = nullCString()
        this.genre = nullCString()
        this.hasAudio = nullCString()
        this.hasVideo = nullCString()
        this.mimeType = nullCString()
        this.trackCount = nullCString()
        this.sampleRate = nullCString()
        this.title = nullCString()
        this.videoHeight = nullCString()
        this.videoWeight = nullCString()
        this.videoOrientation = nullCString()
        this.hdrType = INVALID_INT
        this.location = CLocation()
        this.customInfo = CHashStrStrArr()
        this.isValid = false
    }

    init(metadata: AVMetadata) {
        this.album = optStringToC(metadata.album)
        this.albumArtist = optStringToC(metadata.albumArtist)
        this.artist = optStringToC(metadata.artist)
        this.author = optStringToC(metadata.author)
        this.dateTime = optStringToC(metadata.dateTime)
        this.dateTimeFormat = optStringToC(metadata.dateTimeFormat)
        this.composer = optStringToC(metadata.composer)
        this.duration = optStringToC(metadata.duration)
        this.genre = optStringToC(metadata.genre)
        this.hasAudio = optStringToC(metadata.hasAudio)
        this.hasVideo = optStringToC(metadata.hasVideo)
        this.mimeType = optStringToC(metadata.mimeType)
        this.trackCount = optStringToC(metadata.trackCount)
        this.sampleRate = optStringToC(metadata.sampleRate)
        this.title = optStringToC(metadata.title)
        this.videoHeight = optStringToC(metadata.videoHeight)
        this.videoWeight = optStringToC(metadata.videoWidth)
        this.videoOrientation = optStringToC(metadata.videoOrientation)
        this.hdrType = match (metadata.hdrType) {
            case Some(t) => HdrType.value(t)
            case None => INVALID_INT
        }
        this.location = match (metadata.location) {
            case Some(loc) => CLocation(loc)
            case None => CLocation()
        }
        this.customInfo = match (metadata.customInfo) {
            case Some(map) => CHashStrStrArr(map)
            case None => CHashStrStrArr()
        }
        this.isValid = true
    }

    // 入站转换（AVRecorderConfig.getAVRecorderConfig 方向）：读取并释放 C++ malloc 内存
    func toCJMetadata(): AVMetadata {
        let result = AVMetadata()
        result.album = cStringToOpt(album)
        result.albumArtist = cStringToOpt(albumArtist)
        result.artist = cStringToOpt(artist)
        result.author = cStringToOpt(author)
        result.dateTime = cStringToOpt(dateTime)
        result.dateTimeFormat = cStringToOpt(dateTimeFormat)
        result.composer = cStringToOpt(composer)
        result.duration = cStringToOpt(duration)
        result.genre = cStringToOpt(genre)
        result.hasAudio = cStringToOpt(hasAudio)
        result.hasVideo = cStringToOpt(hasVideo)
        result.mimeType = cStringToOpt(mimeType)
        result.trackCount = cStringToOpt(trackCount)
        result.sampleRate = cStringToOpt(sampleRate)
        result.title = cStringToOpt(title)
        result.videoHeight = cStringToOpt(videoHeight)
        result.videoWidth = cStringToOpt(videoWeight)
        result.videoOrientation = cStringToOpt(videoOrientation)
        if (hdrType >= 0) {
            result.hdrType = HdrType.parse(hdrType)
        }
        if (location.isValid) {
            let loc = Location()
            loc.latitude = location.latitude
            loc.longitude = location.longitude
            result.location = loc
        }
        result.customInfo = customInfo.toHashMap()
        freeStrings()
        return result
    }

    // 出站释放（prepare 方向，C++ 读取后调用）
    func free(): Unit {
        freeStrings()
        customInfo.free()
    }

    private func freeStrings(): Unit {
        unsafe {
            let strings = [album, albumArtist, artist, author, dateTime, dateTimeFormat, composer, duration,
                genre, hasAudio, hasVideo, mimeType, trackCount, sampleRate, title, videoHeight, videoWeight,
                videoOrientation]
            for (s in strings) {
                if (!s.isNull()) {
                    LibC.free(s)
                }
            }
        }
    }
}

// avrecorder_common.h: CAVRecorderConfig
@C
protected struct CAVRecorderConfig {
    CAVRecorderConfig(
        let profile: CAVRecorderProfile,
        let url: CString,
        let audioSourceType: Int32,
        let videoSourceType: Int32,
        let fileGenerationMode: Int32,
        let metadata: CAVMetadata,
        let maxDuration: Int32    // 默认 INT32_MAX
    ) {}

    init() {
        this.profile = CAVRecorderProfile()
        this.url = nullCString()
        this.audioSourceType = INVALID_INT
        this.videoSourceType = INVALID_INT
        this.fileGenerationMode = INVALID_INT
        this.metadata = CAVMetadata()
        this.maxDuration = 2147483647
    }

    init(config: AVRecorderConfig) {
        this.profile = CAVRecorderProfile(config.profile)
        this.url = unsafe { LibC.mallocCString(config.url) }
        this.audioSourceType = match (config.audioSourceType) {
            case Some(t) => AudioSourceType.value(t)
            case None => INVALID_INT
        }
        this.videoSourceType = match (config.videoSourceType) {
            case Some(t) => VideoSourceType.value(t)
            case None => INVALID_INT
        }
        this.fileGenerationMode = match (config.fileGenerationMode) {
            case Some(m) => FileGenerationMode.value(m)
            case None => INVALID_INT
        }
        this.metadata = match (config.metadata) {
            case Some(m) => CAVMetadata(m)
            case None => CAVMetadata()
        }
        this.maxDuration = config.maxDuration ?? 2147483647
    }

    // 入站转换（getAVRecorderConfig 方向）：读取并释放 C++ malloc 内存
    func toCJConfig(): AVRecorderConfig {
        let profile = profile.toCJProfile()
        let urlStr = url.toString()
        let result = AVRecorderConfig(profile, urlStr)
        if (audioSourceType >= 0) {
            result.audioSourceType = AudioSourceType.parse(audioSourceType)
        }
        if (videoSourceType >= 0) {
            result.videoSourceType = VideoSourceType.parse(videoSourceType)
        }
        if (fileGenerationMode >= 0) {
            result.fileGenerationMode = FileGenerationMode.parse(fileGenerationMode)
        }
        if (metadata.isValid) {
            result.metadata = metadata.toCJMetadata()
        } else {
            metadata.free()
        }
        if (maxDuration > 0) {
            result.maxDuration = maxDuration
        }
        unsafe {
            if (!url.isNull()) {
                LibC.free(url)
            }
        }
        return result
    }

    // 出站释放（prepare 方向）
    func free(): Unit {
        profile.free()
        metadata.free()
        unsafe {
            if (!url.isNull()) {
                LibC.free(url)
            }
        }
    }
}

// avrecorder_common.h: CEncoderInfo / CArrEncoderInfo（mimeType 为 CodecMimeType 字符串）
// 本结构由 C++ 构造（入站），无默认 init
@C
protected struct CEncoderInfo {
    CEncoderInfo(
        let mimeType: CString,        // CodecMimeType 字符串
        let `type`: CString,
        let bitRate: CRange,
        let frameRate: CRange,
        let width: CRange,
        let height: CRange,
        let channels: CRange,
        let sampleRates: CArrI32
    ) {}

    // 入站转换 + 释放（getAvailableEncoder 方向）
    func toCJEncoderInfo(): EncoderInfo {
        let result = EncoderInfo()
        if (!mimeType.isNull()) {
            result.mimeType = CodecMimeType.parse(mimeType.toString())
        }
        if (!`type`.isNull()) {
            result.encoderType = `type`.toString()
        }
        result.bitRate = bitRate.toOptRange()
        result.frameRate = frameRate.toOptRange()
        result.width = width.toOptRange()
        result.height = height.toOptRange()
        result.channels = channels.toOptRange()
        unsafe {
            if (!sampleRates.head.isNull() && sampleRates.size > 0) {
                result.sampleRate = Array<Int32>(sampleRates.size, {i => unsafe { sampleRates.head.read(i) }})
                LibC.free<Int32>(sampleRates.head)
            }
        }
        unsafe {
            if (!mimeType.isNull()) {
                LibC.free(mimeType)
            }
            if (!`type`.isNull()) {
                LibC.free(`type`)
            }
        }
        return result
    }
}

@C
protected struct CArrEncoderInfo {
    CArrEncoderInfo(
        let head: CPointer<CEncoderInfo>,
        let size: Int64
    ) {}

    init() {
        this.head = CPointer()
        this.size = 0
    }

    // 入站转换 + 释放
    func toEncoderInfoArray(): Array<EncoderInfo> {
        let result = ArrayList<EncoderInfo>()
        unsafe {
            if (!head.isNull()) {
                for (i in 0..size) {
                    result.add(head.read(i).toCJEncoderInfo())
                }
                LibC.free<CEncoderInfo>(head)
            }
        }
        return result.toArray()
    }
}

// avrecorder_common.h: 采集器信息族
@C
protected struct CAudioCapturerInfo {
    CAudioCapturerInfo(
        let capturerFlags: Int32,
        let source: Int32
    ) {}

    init() {
        this.capturerFlags = 0
        this.source = 0
    }
}

@C
protected struct COptionArr {
    COptionArr(
        let arr: CArrI32,
        let hasValue: Bool
    ) {}
}

@C
protected struct CDeviceDescriptor {
    CDeviceDescriptor(
        let address: CString,
        let channelCounts: CArrI32,
        let channelMasks: CArrI32,
        let deviceRole: Int32,
        let deviceType: Int32,
        let displayName: CString,
        let encodingTypes: COptionArr,
        let id: Int32,
        let name: CString,
        let sampleRates: CArrI32
    ) {}
}

@C
protected struct CArrDeviceDescriptor {
    CArrDeviceDescriptor(
        let head: CPointer<CDeviceDescriptor>,
        let size: Int64
    ) {}

    init() {
        this.head = CPointer()
        this.size = 0
    }

    // 入站释放
    func free(): Unit {
        unsafe {
            if (head.isNull()) {
                return
            }
            for (i in 0..size) {
                let d = head.read(i)
                if (!d.address.isNull()) {
                    LibC.free(d.address)
                }
                if (!d.channelCounts.head.isNull()) {
                    LibC.free<Int32>(d.channelCounts.head)
                }
                if (!d.channelMasks.head.isNull()) {
                    LibC.free<Int32>(d.channelMasks.head)
                }
                if (!d.displayName.isNull()) {
                    LibC.free(d.displayName)
                }
                if (!d.encodingTypes.arr.head.isNull()) {
                    LibC.free<Int32>(d.encodingTypes.arr.head)
                }
                if (!d.name.isNull()) {
                    LibC.free(d.name)
                }
                if (!d.sampleRates.head.isNull()) {
                    LibC.free<Int32>(d.sampleRates.head)
                }
            }
            LibC.free<CDeviceDescriptor>(head)
        }
    }
}

@C
protected struct CAudioCapturerChangeInfo {
    CAudioCapturerChangeInfo(
        let audioCapturerInfo: CAudioCapturerInfo,
        let deviceDescriptors: CArrDeviceDescriptor,
        let muted: Bool,
        let streamId: Int32
    ) {}

    init() {
        this.audioCapturerInfo = CAudioCapturerInfo()
        this.deviceDescriptors = CArrDeviceDescriptor()
        this.muted = false
        this.streamId = 0
    }

    // 入站释放（getCurrentAudioCapturerInfo / onAudioCapturerChange 方向）
    func free(): Unit {
        deviceDescriptors.free()
    }
}

// ---- AVTranscoder ----

// avtranscoder_ffi.h: CAVTransCoderConfig（audioCodecFormat/fileFormat/videoCodecFormat 为字符串字段）
@C
protected struct CAVTransCoderConfig {
    CAVTransCoderConfig(
        let audioBitrate: Int32,
        let audioCodecFormat: CString,
        let fileFormat: CString,
        let videoBitrate: Int32,
        let videoCodecFormat: CString,
        let videoFrameWidth: Int32,
        let videoFrameHeight: Int32
    ) {}

    init(config: AVTranscoderConfig) {
        this.audioBitrate = config.audioBitrate ?? INVALID_INT
        this.audioCodecFormat = match (config.audioCodec) {
            case Some(c) => unsafe { LibC.mallocCString(CodecMimeType.stringValue(c)) }
            case None => nullCString()
        }
        this.fileFormat = match (config.fileFormatRaw) {
            case Some(f) => unsafe { LibC.mallocCString(ContainerFormatType.stringValue(f)) }
            case None => nullCString()
        }
        this.videoBitrate = config.videoBitrate ?? INVALID_INT
        this.videoCodecFormat = match (config.videoCodec) {
            case Some(c) => unsafe { LibC.mallocCString(CodecMimeType.stringValue(c)) }
            case None => nullCString()
        }
        this.videoFrameWidth = config.videoFrameWidth ?? INVALID_INT
        this.videoFrameHeight = config.videoFrameHeight ?? INVALID_INT
    }

    func free(): Unit {
        unsafe {
            if (!audioCodecFormat.isNull()) {
                LibC.free(audioCodecFormat)
            }
            if (!fileFormat.isNull()) {
                LibC.free(fileFormat)
            }
            if (!videoCodecFormat.isNull()) {
                LibC.free(videoCodecFormat)
            }
        }
    }
}

// ---- AVMetadataExtractor（metadatahelper_util.h 布局，与 recorder 的 CAVMetadata 不同）----

// metadatahelper_util.h: CLocation（float 坐标）
@C
protected struct CMetaLocation {
    protected var latitude: Float32
    protected var longitude: Float32

    protected init() {
        latitude = 0.0
        longitude = 0.0
    }

    protected func toCJObject(): Location {
        let result = Location()
        result.latitude = Float64(latitude)
        result.longitude = Float64(longitude)
        return result
    }
}

// metadatahelper_util.h: CCustomInfo
@C
protected struct CCustomInfo {
    protected var key: CPointer<CString>
    protected var value: CPointer<CString>
    protected var size: Int64

    protected init() {
        key = CPointer<CString>()
        value = CPointer<CString>()
        size = 0
    }

    protected func toCJObject(): HashMap<String, String> {
        return HashMap<String, String>(size) {
            index: Int64 => unsafe {
                let keyPtr = (key + index).read()
                let valuePtr = (value + index).read()
                (keyPtr.toString(), valuePtr.toString())
            }
        }
    }

    protected mut func free(): Unit {
        unsafe {
            for (index in 0..size) {
                LibC.free((key + index).read())
                LibC.free((value + index).read())
            }
            LibC.free(key)
            LibC.free(value)
            size = 0
        }
    }
}

// metadatahelper_util.h: CAVMetadata（fetchMetadata 出参）
@C
protected struct CMetaAVMetadata {
    protected var album: CString
    protected var albumArtist: CString
    protected var artist: CString
    protected var author: CString
    protected var dateTime: CString
    protected var dateTimeFormat: CString
    protected var composer: CString
    protected var duration: CString
    protected var genre: CString
    protected var hasAudio: CString
    protected var hasVideo: CString
    protected var mimeType: CString
    protected var trackCount: CString
    protected var sampleRate: CString
    protected var title: CString
    protected var videoHeight: CString
    protected var videoWidth: CString
    protected var videoOrientation: CString
    protected var hdrType: Int32
    protected var location: CMetaLocation
    protected var customInfo: CCustomInfo

    protected init() {
        album = CString(CPointer())
        albumArtist = CString(CPointer())
        artist = CString(CPointer())
        author = CString(CPointer())
        dateTime = CString(CPointer())
        dateTimeFormat = CString(CPointer())
        composer = CString(CPointer())
        duration = CString(CPointer())
        genre = CString(CPointer())
        hasAudio = CString(CPointer())
        hasVideo = CString(CPointer())
        mimeType = CString(CPointer())
        trackCount = CString(CPointer())
        sampleRate = CString(CPointer())
        title = CString(CPointer())
        videoHeight = CString(CPointer())
        videoWidth = CString(CPointer())
        videoOrientation = CString(CPointer())
        hdrType = 0
        location = CMetaLocation()
        customInfo = CCustomInfo()
    }

    func toOptionString(str: CString): ?String {
        if (str.isEmpty()) {
            None<String>
        } else {
            str.toString()
        }
    }

    protected mut func toCJObject(): AVMetadata {
        let result = AVMetadata()
        result.album = toOptionString(album)
        result.albumArtist = toOptionString(albumArtist)
        result.artist = toOptionString(artist)
        result.author = toOptionString(author)
        result.dateTime = toOptionString(dateTime)
        result.dateTimeFormat = toOptionString(dateTimeFormat)
        result.composer = toOptionString(composer)
        result.duration = toOptionString(duration)
        result.genre = toOptionString(genre)
        result.hasAudio = toOptionString(hasAudio)
        result.hasVideo = toOptionString(hasVideo)
        result.mimeType = toOptionString(mimeType)
        result.trackCount = toOptionString(trackCount)
        result.sampleRate = toOptionString(sampleRate)
        result.title = toOptionString(title)
        result.videoHeight = toOptionString(videoHeight)
        result.videoWidth = toOptionString(videoWidth)
        result.videoOrientation = toOptionString(videoOrientation)
        if (hdrType >= 0) {
            result.hdrType = HdrType.parse(hdrType)
        }
        result.location = location.toCJObject()
        result.customInfo = customInfo.toCJObject()
        freeStrings()
        customInfo.free()
        return result
    }
    protected mut func freeStrings(): Unit {
        unsafe {
            let strings = [album, albumArtist, artist, author, dateTime, dateTimeFormat, composer, duration,
                genre, hasAudio, hasVideo, mimeType, trackCount, sampleRate, title, videoHeight, videoWidth,
                videoOrientation]
            for (s in strings) {
                if (!s.isNull()) {
                    LibC.free(s)
                }
            }
        }
    }
}

// ---- 音频侧依赖（镜像 multimedia_audio_ffi.h）----

@C
protected struct CAudioRendererInfo {
    CAudioRendererInfo(
        let usage: Int32,
        let rendererFlags: Int32
    ) {}

    init() {
        this.usage = 0
        this.rendererFlags = 0
    }
}

@C
protected struct CAudioStreamDeviceChangeInfo {
    CAudioStreamDeviceChangeInfo(
        let changeReason: Int32,
        let deviceDescriptors: CArrDeviceDescriptor
    ) {}

    init() {
        this.changeReason = 0
        this.deviceDescriptors = CArrDeviceDescriptor()
    }

    // 入站释放（onAudioOutputDeviceChangeWithInfo 方向）
    func free(): Unit {
        deviceDescriptors.free()
    }
}

// ============================================================================
// 四、foreign func 声明（与 C++ FFI_EXPORT 符号一一对应）
// ============================================================================

foreign {
    // ------------------------------------------------------------------
    // AVPlayer（cj_avplayer_ffi.h）
    // ------------------------------------------------------------------

    // 创建
    func FfiMediaCreateAVPlayer(errCode: CPointer<Int32>): Int64

    // 属性 Get/Set
    func FfiMediaAVPlayerGetUrl(id: Int64, errCode: CPointer<Int32>): CString
    func FfiMediaAVPlayerSetUrl(id: Int64, url: CString, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetAVFileDescriptor(id: Int64, errCode: CPointer<Int32>): CAVFileDescriptor
    func FfiMediaAVPlayerSetAVFileDescriptor(id: Int64, fileDescriptor: CAVFileDescriptor, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetDataSrc(id: Int64, errCode: CPointer<Int32>): CAVDataSrcDescriptor
    func FfiMediaAVPlayerSetDataSrc(id: Int64, dataSrcDescriptor: CAVDataSrcDescriptor, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetSurfaceID(id: Int64, errCode: CPointer<Int32>): CString
    func FfiMediaAVPlayerSetSurfaceID(id: Int64, surfaceId: CString, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetLoop(id: Int64, errCode: CPointer<Int32>): Bool
    func FfiMediaAVPlayerSetLoop(id: Int64, loop: Bool, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetVideoScaleType(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiMediaAVPlayerSetVideoScaleType(id: Int64, videoScaleType: Int32, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetAudioInterruptMode(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiMediaAVPlayerSetAudioInterruptMode(id: Int64, interruptMode: Int32, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetAudioRendererInfo(id: Int64, errCode: CPointer<Int32>): CAudioRendererInfo
    func FfiMediaAVPlayerSetAudioRendererInfo(id: Int64, info: CAudioRendererInfo, errCode: CPointer<Int32>): Unit
    func FfiMediaAVPlayerGetState(id: Int64, errCode: CPointer<Int32>): CString
    func FfiMediaAVPlayerGetCurrentTime(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiMediaAVPlayerGetDuration(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiMediaAVPlayerGetWidth(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiMediaAVPlayerGetHeight(id: Int64, errCode: CPointer<Int32>): Int32

    // 生命周期（同步返回错误码）
    func FfiMediaAVPlayerPrepare(id: Int64): Int32
    func FfiMediaAVPlayerPlay(id: Int64): Int32
    func FfiMediaAVPlayerPause(id: Int64): Int32
    func FfiMediaAVPlayerStop(id: Int64): Int32
    func FfiMediaAVPlayerReset(id: Int64): Int32
    func FfiMediaAVPlayerRelease(id: Int64): Int32
    func FfiMediaAVPlayerSeek(id: Int64, time: Int32, mode: Int32): Int32

    // 控制
    func FfiMediaAVPlayerSetPlaybackStrategy(id: Int64, strategy: CPlayStrategy): Int32
    func FfiMediaAVPlayerSetMediaMuted(id: Int64, mediaType: Int32, muted: Bool): Int32
    func FfiMediaAVPlayerGetSelectedTracks(id: Int64, errCode: CPointer<Int32>): CArrI32
    func FfiMediaAVPlayerSelectTrack(id: Int64, index: Int32, mode: Int32): Int32
    func FfiMediaAVPlayerDeselectTrack(id: Int64, index: Int32): Int32
    func FfiMediaAVPlayerSetBitrate(id: Int64, bitrate: Int32): Unit
    func FfiMediaAVPlayerSetVolume(id: Int64, volume: Float32): Unit
    func FfiMediaAVPlayerAddSubtitleFromUrl(id: Int64, url: CString): Int32
    func FfiMediaAVPlayerGetPlaybackInfo(id: Int64, errCode: CPointer<Int32>): CArrCPlaybackInfo
    func FfiMediaAVPlayerGetTrackDescription(id: Int64, errCode: CPointer<Int32>): CArrCMediaDescription

    // 事件注册/注销（callbackId = CallbackNParam.getID()）
    func FfiMediaAVPlayerOnStateChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffStateChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffStateChangeAll(id: Int64): Int32
    func FfiMediaAVPlayerOnError(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffError(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffErrorAll(id: Int64): Int32
    func FfiMediaAVPlayerOnSeekDone(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffSeekDone(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffSeekDoneAll(id: Int64): Int32
    func FfiMediaAVPlayerOnPlaybackRateDone(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffPlaybackRateDone(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffPlaybackRateDoneAll(id: Int64): Int32
    func FfiMediaAVPlayerOnBitRateDone(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffBitRateDone(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffBitRateDoneAll(id: Int64): Int32
    func FfiMediaAVPlayerOnAvailableBitrates(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAvailableBitrates(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAvailableBitratesAll(id: Int64): Int32
    func FfiMediaAVPlayerOnVolumeChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffVolumeChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffVolumeChangeAll(id: Int64): Int32
    func FfiMediaAVPlayerOnEndOfStream(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffEndOfStream(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffEndOfStreamAll(id: Int64): Int32
    func FfiMediaAVPlayerOnTimeUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffTimeUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffTimeUpdateAll(id: Int64): Int32
    func FfiMediaAVPlayerOnDurationUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffDurationUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffDurationUpdateAll(id: Int64): Int32
    func FfiMediaAVPlayerOnBufferingUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffBufferingUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffBufferingUpdateAll(id: Int64): Int32
    func FfiMediaAVPlayerOnStartRenderFrame(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffStartRenderFrame(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffStartRenderFrameAll(id: Int64): Int32
    func FfiMediaAVPlayerOnVideoSizeChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffVideoSizeChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffVideoSizeChangeAll(id: Int64): Int32
    func FfiMediaAVPlayerOnAudioInterrupt(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAudioInterrupt(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAudioInterruptAll(id: Int64): Int32
    func FfiMediaAVPlayerOnAudioDeviceChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAudioDeviceChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAudioDeviceChangeAll(id: Int64): Int32
    func FfiMediaAVPlayerOnSubtitleUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffSubtitleUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffSubtitleUpdateAll(id: Int64): Int32
    func FfiMediaAVPlayerOnTrackChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffTrackChange(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffTrackChangeAll(id: Int64): Int32
    func FfiMediaAVPlayerOnTrackInfoUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffTrackInfoUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffTrackInfoUpdateAll(id: Int64): Int32
    func FfiMediaAVPlayerOnAmplitudeUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAmplitudeUpdate(id: Int64, callbackId: Int64): Int32
    func FfiMediaAVPlayerOffAmplitudeUpdateAll(id: Int64): Int32

    // ------------------------------------------------------------------
    // AVRecorder（avrecorder_ffi.h）；On/Off type：1=StateChange, 2=Error, 3=AudioCapturerChange
    // ------------------------------------------------------------------
    func FfiOHOSMediaAVRecorderCreateAVRecorder(errCode: CPointer<Int32>): Int64
    func FfiOHOSMediaAVRecorderPrepare(id: Int64, config: CAVRecorderConfig): Int32
    func FfiOHOSMediaAVRecorderGetInputSurface(id: Int64, errCode: CPointer<Int32>): CString
    func FfiOHOSMediaAVRecorderStart(id: Int64): Int32
    func FfiOHOSMediaAVRecorderPause(id: Int64): Int32
    func FfiOHOSMediaAVRecorderResume(id: Int64): Int32
    func FfiOHOSMediaAVRecorderStop(id: Int64): Int32
    func FfiOHOSMediaAVRecorderReset(id: Int64): Int32
    func FfiOHOSMediaAVRecorderRelease(id: Int64): Int32
    func FfiOHOSMediaAVRecorderGetAVRecorderConfig(id: Int64, errCode: CPointer<Int32>): CAVRecorderConfig
    func FfiOHOSMediaAVRecorderGetAudioCapturerMaxAmplitude(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiOHOSMediaAVRecorderUpdateRotation(id: Int64, rotation: Int32, errCode: CPointer<Int32>): Unit
    func FfiOHOSMediaAVRecorderOn(id: Int64, eventType: Int32, callbackId: Int64): Int32
    func FfiOHOSMediaAVRecorderOff(id: Int64, eventType: Int32): Int32
    func FfiOHOSMediaAVRecorderOffWithCallbackId(id: Int64, eventType: Int32, callbackId: Int64): Int32
    func FfiOHOSMediaAVRecorderGetCurrentAudioCapturerInfo(id: Int64, errCode: CPointer<Int32>): CAudioCapturerChangeInfo
    func FfiOHOSMediaAVRecorderGetEncoderInfo(id: Int64, errCode: CPointer<Int32>): CArrEncoderInfo
    func FfiOHOSMediaAVRecorderGetState(id: Int64, errCode: CPointer<Int32>): CString

    // ------------------------------------------------------------------
    // SoundPool（soundpool_ffi.h）；Off type：0=LoadCompleted, 1=PlayFinished, 2=Error
    // ------------------------------------------------------------------
    func FfiSoundPoolCreateSoundPool(maxStreams: Int32, info: CAudioRendererInfo, errorCode: CPointer<Int32>): Int64
    func FfiSoundPoolLoadURI(id: Int64, uri: CString, errorCode: CPointer<Int32>): Int32
    func FfiSoundPoolLoad(id: Int64, fd: Int32, offset: Int64, length: Int64, errorCode: CPointer<Int32>): Int32
    func FfiSoundPoolPlayParam(id: Int64, soundID: Int32, params: CPlayParameters, errorCode: CPointer<Int32>): Int32
    func FfiSoundPoolPlay(id: Int64, soundID: Int32, errorCode: CPointer<Int32>): Int32
    func FfiSoundPoolStop(id: Int64, streamID: Int32): Int32
    func FfiSoundPoolSetLoop(id: Int64, streamID: Int32, loop: Int32): Int32
    func FfiSoundPoolSetPriority(id: Int64, streamID: Int32, priority: Int32): Int32
    func FfiSoundPoolSetVolume(id: Int64, streamID: Int32, leftVolume: Float32, rightVolume: Float32): Int32
    func FfiSoundPoolUnload(id: Int64, soundID: Int32): Int32
    func FfiSoundPoolRelease(id: Int64): Int32
    func FfiSoundPoolOnLoadCompleted(id: Int64, callbackId: Int64): Unit
    func FfiSoundPoolOnPlayFinished(id: Int64, callbackId: Int64): Unit
    func FfiSoundPoolOnError(id: Int64, callbackId: Int64): Unit
    func FfiSoundPoolOff(id: Int64, eventType: Int8): Unit

    // ------------------------------------------------------------------
    // AVTranscoder（avtranscoder_ffi.h）
    // ------------------------------------------------------------------
    func FfiAVTranscoderCreateAVTranscoder(errCode: CPointer<Int32>): Int64
    func FfiAVTranscoderPrepare(id: Int64, config: CAVTransCoderConfig): Int32
    func FfiAVTranscoderStart(id: Int64): Int32
    func FfiAVTranscoderPause(id: Int64): Int32
    func FfiAVTranscoderResume(id: Int64): Int32
    func FfiAVTranscoderCancel(id: Int64): Int32
    func FfiAVTranscoderRelease(id: Int64): Int32
    func FfiAVTranscoderGetFdSrc(id: Int64, errCode: CPointer<Int32>): CAVFileDescriptor
    func FfiAVTranscoderSetFdSrc(id: Int64, fdSrc: CAVFileDescriptor): Int32
    func FfiAVTranscoderGetFdDst(id: Int64, errCode: CPointer<Int32>): Int32
    func FfiAVTranscoderSetFdDst(id: Int64, fdDst: Int32): Int32
    func FfiAVTranscoderOnProgressUpdate(id: Int64, callbackId: Int64): Int32
    func FfiAVTranscoderOffProgressUpdate(id: Int64): Int32
    func FfiAVTranscoderOffProgressUpdateWithCallbackId(id: Int64, callbackId: Int64): Int32
    func FfiAVTranscoderOnComplete(id: Int64, callbackId: Int64): Int32
    func FfiAVTranscoderOffComplete(id: Int64): Int32
    func FfiAVTranscoderOffCompleteWithCallbackId(id: Int64, callbackId: Int64): Int32
    func FfiAVTranscoderOnError(id: Int64, callbackId: Int64): Int32
    func FfiAVTranscoderOffError(id: Int64): Int32
    func FfiAVTranscoderOffErrorWithCallbackId(id: Int64, callbackId: Int64): Int32

    // ------------------------------------------------------------------
    // AVMetadataExtractor（metadatahelper_ffi.h）
    // 注意：AVImageGenerator 的 5 个声明在 avimage_generator.cj 内联，勿重复
    // ------------------------------------------------------------------
    func FfiCreateAVMetadataExtractor(): Int64
    func FfiFetchMetadata(id: Int64, data: CPointer<CMetaAVMetadata>): Int32
    func FfiAVMetadataExtractorGetFdSrc(id: Int64, fd: CPointer<CAVFileDescriptor>): Int32
    func FfiAVMetadataExtractorSetFdSrc(id: Int64, fd: CAVFileDescriptor): Int32
    func FfiAVMetadataExtractorRelease(id: Int64): Int32
}
