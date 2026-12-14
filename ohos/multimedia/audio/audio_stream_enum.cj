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

package ohos.multimedia.audio

import ohos.business_exception.BusinessException
import ohos.labels.APILevel
import std.deriving.Derive

// Single source of truth mapping each AudioSessionDeactivatedReason variant to its numeric value.
// Used by both AudioSessionDeactivatedReason.getValue and AudioSessionDeactivatedReason.parse.
let AUDIO_SESSION_DEACTIVATED_REASON_VALUES: Array<(AudioSessionDeactivatedReason, Int32)> = [
    (AudioSessionDeactivatedReason.DeactivatedLowerPriority, 0),
    (AudioSessionDeactivatedReason.DeactivatedTimeout, 1)
]

/**
 * Enumerates the reasons for deactivating an audio session.
 */
@Derive[Equatable, ToString]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Audio.Core"
]
public enum AudioSessionDeactivatedReason {
    /**
     * The application focus is preempted.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    DeactivatedLowerPriority
    |
    /**
     * The audio session times out.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    DeactivatedTimeout
    | ...

    func getValue(): Int32 {
        for ((item, itemValue) in AUDIO_SESSION_DEACTIVATED_REASON_VALUES) {
            if (item == this) {
                return itemValue
            }
        }
        throw BusinessException(ERR_INVALID_PARAM, "AudioSessionDeactivatedReason: unknown variant")
    }

    static func parse(value: Int32): AudioSessionDeactivatedReason {
        for ((item, itemValue) in AUDIO_SESSION_DEACTIVATED_REASON_VALUES) {
            if (itemValue == value) {
                return item
            }
        }
        throw BusinessException(ERR_INVALID_PARAM, "AudioSessionDeactivatedReason: value ${value} is invalid")
    }
}

// Single source of truth mapping each SourceType variant to its numeric value.
// Used by both SourceType.getValue and SourceType.parse.
let SOURCE_TYPE_VALUES: Array<(SourceType, Int32)> = [
    (SourceType.SourceTypeMic, 0),
    (SourceType.SourceTypeVoiceRecognition, 1),
    (SourceType.SourceTypeVoiceCommunication, 7),
    (SourceType.SourceTypeVoiceMessage, 10),
    (SourceType.SourceTypeCamcorder, 13)
]

/**
 * Enumerates the types of audio streams captured.
 */
@Derive[Equatable, ToString]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Audio.Core"
]
public enum SourceType {
    /**
     * Invalid audio source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    SourceTypeInvalid
    |
    /**
     * Mic source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    SourceTypeMic
    |
    /**
     * Voice recognition source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    SourceTypeVoiceRecognition
    |
    /**
     * Voice communication source. (The 3A algorithm is not enabled if recording is started independently. It is enabled
     * when the AudioRenderer of the STREAM_USAGE_VOICE_COMMUNICATION or
     * STREAM_USAGE_VIDEO_COMMUNICATION type is also used to start playback.)
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    SourceTypeVoiceCommunication
    |
    /**
     * Voice message source.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    SourceTypeVoiceMessage
    |
    /**
     * Camcorder source type.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    SourceTypeCamcorder
    | ...

    func getValue(): Int32 {
        for ((item, itemValue) in SOURCE_TYPE_VALUES) {
            if (item == this) {
                return itemValue
            }
        }
        throw BusinessException(ERR_INVALID_PARAM, "SourceType: unknown variant")
    }

    static func parse(value: Int32): SourceType {
        for ((item, itemValue) in SOURCE_TYPE_VALUES) {
            if (itemValue == value) {
                return item
            }
        }
        throw BusinessException(ERR_INVALID_PARAM, "SourceType: value ${value} is invalid")
    }
}

// Single source of truth mapping each StreamUsage variant to its numeric value.
let STREAM_USAGE_VALUES: Array<(StreamUsage, Int32)> = [
    (StreamUsage.StreamUsageUnknown, 0),
    (StreamUsage.StreamUsageMusic, 1),
    (StreamUsage.StreamUsageVoiceCommunication, 2),
    (StreamUsage.StreamUsageVoiceAssistant, 3),
    (StreamUsage.StreamUsageAlarm, 4),
    (StreamUsage.StreamUsageVoiceMessage, 5),
    (StreamUsage.StreamUsageRingtone, 6),
    (StreamUsage.StreamUsageNotification, 7),
    (StreamUsage.StreamUsageAccessibility, 8),
    (StreamUsage.StreamUsageMovie, 10),
    (StreamUsage.StreamUsageGame, 11),
    (StreamUsage.StreamUsageAudiobook, 12),
    (StreamUsage.StreamUsageNavigation, 13),
    (StreamUsage.StreamUsageVideoCommunication, 17)
]

/**
 * Enumerates the types of audio streams played.
 */
@Derive[Equatable, ToString]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Audio.Core"
]
public enum StreamUsage {
    /**
     * Unknown content.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageUnknown
    |
    /**
     * Music.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageMusic
    |
    /**
     * VoIP voice call. (The 3A algorithm is enabled when this stream starts.)
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageVoiceCommunication
    |
    /**
     * Voice assistant.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageVoiceAssistant
    |
    /**
     * Audio stream for alarming.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageAlarm
    |
    /**
     * Voice message.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageVoiceMessage
    |
    /**
     * Ringtone.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageRingtone
    |
    /**
     * Notification.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageNotification
    |
    /**
     * Accessibility.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageAccessibility
    |
    /**
     * Movie or video.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageMovie
    |
    /**
     * Gaming.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageGame
    |
    /**
     * Audiobooks (including crosstalks and storytelling), news radio, and podcasts.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageAudiobook
    |
    /**
     * Navigation.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageNavigation
    |
    /**
     * VoIP video call. (The 3A algorithm is enabled when this stream starts.)
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Audio.Core"
    ]
    StreamUsageVideoCommunication
    | ...

    // 跨包枚举转换（ohos.multimedia.media 等）：protected 对 ohos.* 同模块的包可见
    // （应用模块编译期拒绝），不进入对外 API 面。
    protected func getValue(): Int32 {
        for ((item, itemValue) in STREAM_USAGE_VALUES) {
            if (item == this) {
                return itemValue
            }
        }
        throw BusinessException(ERR_INVALID_PARAM, "StreamUsage: unknown variant")
    }

    protected static func parse(value: Int32): StreamUsage {
        if (let Some(usage) <- findByValue(value)) {
            return usage
        }
        throw BusinessException(ERR_INVALID_PARAM, "StreamUsage: value ${value} is invalid")
    }

    static func parseOrUnknown(value: Int32): StreamUsage {
        findByValue(value) ?? StreamUsageUnknown
    }

    private static func findByValue(value: Int32): ?StreamUsage {
        for ((item, itemValue) in STREAM_USAGE_VALUES) {
            if (itemValue == value) {
                return Some(item)
            }
        }
        None
    }
}
