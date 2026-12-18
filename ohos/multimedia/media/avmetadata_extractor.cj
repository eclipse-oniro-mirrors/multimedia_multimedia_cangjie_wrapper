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
import ohos.labels.APILevel
import ohos.ffi.{RemoteDataLite, releaseFFIData}

import std.collection.HashMap
import std.deriving.Derive

class AVMetadataExtractorImpl <: RemoteDataLite {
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
 * Creates an AVMetadataExtractor instance. This API uses an asynchronous callback to return the result.
 *
 * @param { AsyncCallback<AVMetadataExtractor> } callback - Callback used to return the result. If the
 * operation is
 *     successful, **err** is **undefined** and **data** is the AVMetadataExtractor instance created; otherwise,
 *     **err** is an error object.
 * @throws { BusinessException } 5400101 - No memory. Returned by callback.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
    throwexception: true
]
public func createAVMetadataExtractor(callback: AsyncCallback<AVMetadataExtractor>): Unit {
    spawn { =>
        // C++ 无 errCode 出参，返回值<=0 视为创建失败
        let id = unsafe { FfiCreateAVMetadataExtractor() }
        if (id <= 0) {
            AV_PLAYER_LOG.error("AVMetadataExtractor createAVMetadataExtractor failed: no memory")
            callback(Some(BusinessException(MEDIA_MEMORY_ERROR, "No memory.")), None)
            return
        }
        callback(None, Some(AVMetadataExtractor(id)))
    }
    return ()
}

/**
 * AVMetadataExtractor is a class for metadata retrieval. It provides APIs to obtain metadata and thumbnails from
 * media assets. Before calling any API of AVMetadataExtractor, you must use
 * media.createAVMetadataExtractor
 * to create an AVMetadataExtractor instance.
 *
 * For details about the demo of obtaining audio or video metadata and video thumbnails, see
 * Using AVMetadataExtractor to Extract Audio and Video Metadata (ArkTS).
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
]
public class AVMetadataExtractor {
    private var avMetadataExtractorImpl: AVMetadataExtractorImpl

    init(id: Int64) {
        this.avMetadataExtractorImpl = AVMetadataExtractorImpl(id)
    }

    /**
     * Media file descriptor, which specifies the data source. Before obtaining metadata, you must set the data source
     * through **fdSrc**.
     *
     * There is a media file that stores continuous assets, the address offset is 0, and the byte length is 100. Its
     * file descriptor is **AVFileDescriptor { fd = resourceHandle; offset = 0; length = 100; }**.
     *
     * **NOTE**
     *
     * After the resource handle (FD) is transferred to an AVMetadataExtractor instance, do not use the
     * resource handle
     * to perform other read and write operations, including but not limited to transferring this handle to other
     * AVPlayer, AVMetadataExtractor, AVImageGenerator, or AVTranscoder instance. Competition occurs when multiple
     * AVMetadataExtractor use the same resource handle to read and write files at the same time, resulting in
     * errors in
     * obtaining data.
     *
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop fdSrc: ?AVFileDescriptor {
        get() {
            var cFd = CAVFileDescriptor(0, 0, -1)
            let errCode = unsafe { FfiAVMetadataExtractorGetFdSrc(avMetadataExtractorImpl.id, inout cFd) }
            throwIfNotSuccess(errCode, "AVMetadataExtractor", "get fdSrc")
            // C++ 侧无"未设置"信号，恒返回 Some（未设置时为零值）
            return Some(cFd.toCJObject())
        }
        set(value) {
            match (value) {
                case Some(fd) =>
                    let errCode = unsafe { FfiAVMetadataExtractorSetFdSrc(avMetadataExtractorImpl.id, CAVFileDescriptor(fd)) }
                    throwIfNotSuccess(errCode, "AVMetadataExtractor", "set fdSrc")
                case None =>
                    AV_PLAYER_LOG.error("AVMetadataExtractor set fdSrc failed: None is not supported")
            }
        }
    }

    /**
     * Obtains the media metadata. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<AVMetadata> } callback - Callback used to return the result, which is
     * an AVMetadata
     *     instance.
     * @throws { BusinessException } 5400102 - Operation not allowed. Returned by callback.
     * @throws { BusinessException } 5400106 - Unsupported format. Returned by callback.
     * @throws { BusinessException } 5411012 - Http cleartext traffic is not permitted.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
        throwexception: true
    ]
    public func fetchMetadata(callback: AsyncCallback<AVMetadata>): Unit {
        var cMetadata = CMetaAVMetadata()
        let errCode = unsafe { FfiFetchMetadata(avMetadataExtractorImpl.id, inout cMetadata) }
        // 消费式转换（toCJObject 释放全部 C++ malloc 内存）
        let metadata = cMetadata.toCJObject()
        invokeAsyncCallbackData(callback, errCode, metadata, "AVMetadataExtractor", "fetchMetadata")
    }

    /**
     * Releases this AVMetadataExtractor instance. This API uses an asynchronous callback to return the result.
     *
     * @param { AsyncCallback<Unit> } callback - Callback used to return the result. If the operation
     * is successful,
     *     **err** is **undefined**; otherwise, **err** is an error object.
     * @throws { BusinessException } 5400102 - Operation not allowed. Returned by callback.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor",
        throwexception: true
    ]
    public func release(callback: AsyncCallback<Unit>): Unit {
        let errCode = unsafe { FfiAVMetadataExtractorRelease(avMetadataExtractorImpl.id) }
        invokeAsyncCallbackUnit(callback, errCode, "AVMetadataExtractor", "release")
    }
}

class AVMetadataImpl {
    var album_: ?String = None
    var albumArtist_: ?String = None
    var artist_: ?String = None
    var author_: ?String = None
    var dateTime_: ?String = None
    var dateTimeFormat_: ?String = None
    var composer_: ?String = None
    var duration_: ?String = None
    var genre_: ?String = None
    var hasAudio_: ?String = None
    var hasVideo_: ?String = None
    var mimeType_: ?String = None
    var trackCount_: ?String = None
    var sampleRate_: ?String = None
    var title_: ?String = None
    var videoHeight_: ?String = None
    var videoWidth_: ?String = None
    var videoOrientation_: ?String = None
    var hdrType_: ?HdrType = None
    var location_: ?Location = None
    var customInfo_: ?HashMap<String, String> = None
}

/**
 * Defines the audio and video metadata. Parameters that are not declared as read-only in
 * AVRecorderConfig can be used as input parameters for recording of
 * AVRecorder.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
]
public class AVMetadata {
    private var avMetadataImpl: AVMetadataImpl = AVMetadataImpl()

    /**
     * Title of the album. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop album: ?String {
        get() {
            return avMetadataImpl.album_
        }
        set(value) {
            avMetadataImpl.album_ = value
        }
    }

    /**
     * Artist of the album. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop albumArtist: ?String {
        get() {
            return avMetadataImpl.albumArtist_
        }
        set(value) {
            avMetadataImpl.albumArtist_ = value
        }
    }

    /**
     * Artist of the media asset. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop artist: ?String {
        get() {
            return avMetadataImpl.artist_
        }
        set(value) {
            avMetadataImpl.artist_ = value
        }
    }

    /**
     * Author of the media asset. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop author: ?String {
        get() {
            return avMetadataImpl.author_
        }
        set(value) {
            avMetadataImpl.author_ = value
        }
    }

    /**
     * Time when the media asset is created. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop dateTime: ?String {
        get() {
            return avMetadataImpl.dateTime_
        }
        set(value) {
            avMetadataImpl.dateTime_ = value
        }
    }

    /**
     * Time when the media asset is created. The value is in the YYYY-MM-DD HH:mm:ss format.
     * This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop dateTimeFormat: ?String {
        get() {
            return avMetadataImpl.dateTimeFormat_
        }
        set(value) {
            avMetadataImpl.dateTimeFormat_ = value
        }
    }

    /**
     * Composer of the media asset. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop composer: ?String {
        get() {
            return avMetadataImpl.composer_
        }
        set(value) {
            avMetadataImpl.composer_ = value
        }
    }

    /**
     * Duration of the media asset. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop duration: ?String {
        get() {
            return avMetadataImpl.duration_
        }
        set(value) {
            avMetadataImpl.duration_ = value
        }
    }

    /**
     * Type or genre of the media asset.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop genre: ?String {
        get() {
            return avMetadataImpl.genre_
        }
        set(value) {
            avMetadataImpl.genre_ = value
        }
    }

    /**
     * Whether the media asset contains audio. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop hasAudio: ?String {
        get() {
            return avMetadataImpl.hasAudio_
        }
        set(value) {
            avMetadataImpl.hasAudio_ = value
        }
    }

    /**
     * Whether the media asset contains a video. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop hasVideo: ?String {
        get() {
            return avMetadataImpl.hasVideo_
        }
        set(value) {
            avMetadataImpl.hasVideo_ = value
        }
    }

    /**
     * MIME type of the media asset. This parameter is not supported in AVRecorder settings.
     * Some example mime types include: "video/mp4", "audio/mp4", "audio/amr-wb".
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop mimeType: ?String {
        get() {
            return avMetadataImpl.mimeType_
        }
        set(value) {
            avMetadataImpl.mimeType_ = value
        }
    }

    /**
     * Number of tracks of the media asset. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop trackCount: ?String {
        get() {
            return avMetadataImpl.trackCount_
        }
        set(value) {
            avMetadataImpl.trackCount_ = value
        }
    }

    /**
     * Audio sampling rate, in Hz. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop sampleRate: ?String {
        get() {
            return avMetadataImpl.sampleRate_
        }
        set(value) {
            avMetadataImpl.sampleRate_ = value
        }
    }

    /**
     * Title of the media asset. This parameter is not supported in AVRecorder settings.
     * This parameter is read-only in the current version.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop title: ?String {
        get() {
            return avMetadataImpl.title_
        }
        set(value) {
            avMetadataImpl.title_ = value
        }
    }

    /**
     * Video height, in px. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop videoHeight: ?String {
        get() {
            return avMetadataImpl.videoHeight_
        }
        set(value) {
            avMetadataImpl.videoHeight_ = value
        }
    }

    /**
     * Video width, in px. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop videoWidth: ?String {
        get() {
            return avMetadataImpl.videoWidth_
        }
        set(value) {
            avMetadataImpl.videoWidth_ = value
        }
    }

    /**
     * Video rotation direction, in degrees.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop videoOrientation: ?String {
        get() {
            return avMetadataImpl.videoOrientation_
        }
        set(value) {
            avMetadataImpl.videoOrientation_ = value
        }
    }

    /**
     * HDR type of the media asset. This parameter is not supported in AVRecorder settings.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop hdrType: ?HdrType {
        get() {
            return avMetadataImpl.hdrType_
        }
        set(value) {
            avMetadataImpl.hdrType_ = value
        }
    }

    /**
     * Geographical location of the media asset.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop location: ?Location {
        get() {
            return avMetadataImpl.location_
        }
        set(value) {
            avMetadataImpl.location_ = value
        }
    }

    /**
     * Custom key-value mappings obtained from **moov.meta.list**.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.AVMetadataExtractor"
    ]
    public mut prop customInfo: ?HashMap<String, String> {
        get() {
            return avMetadataImpl.customInfo_
        }
        set(value) {
            avMetadataImpl.customInfo_ = value
        }
    }
}

/**
 * Enumerates the HDR types.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum HdrType {
    /**
     * No HDR.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AvHdrTypeNone
    |
    /**
     * HDR VIVID.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    AvHdrTypeVivid
    | ...

    static func value(hdrType: HdrType): Int32 {
        match (hdrType) {
            case HdrType.AvHdrTypeNone => 0
            case HdrType.AvHdrTypeVivid => 1
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }

    static func parse(value: Int32): HdrType {
        match (value) {
            case 0 => HdrType.AvHdrTypeNone
            case 1 => HdrType.AvHdrTypeVivid
            case _ => throw BusinessException(MEDIA_UNSUPPORTED_FORMAT, "The type is not supported.")
        }
    }
}

class LocationImpl {
    var latitude_: Float64 = 0.0
    var longitude_: Float64 = 0.0
}

/**
 * Provides the geographical location definitions for media resources.
 */
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public class Location {
    private var locationImpl: LocationImpl = LocationImpl()

    /**
     * Latitude.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop latitude: Float64 {
        get() {
            return locationImpl.latitude_
        }
        set(value) {
            locationImpl.latitude_ = value
        }
    }

    /**
     * Longitude.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    public mut prop longitude: Float64 {
        get() {
            return locationImpl.longitude_
        }
        set(value) {
            locationImpl.longitude_ = value
        }
    }
}
