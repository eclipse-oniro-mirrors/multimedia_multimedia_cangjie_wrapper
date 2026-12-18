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

import ohos.labels.APILevel

import std.deriving.Derive

/**
 * Enumerates the reasons for the state transition of the AVPlayer or AVRecorder instance. The enum value is reported
 * together with **state**.
 */
@Derive[ToString, Equatable]
@!APILevel[
    since: "26.1.0",
    syscap: "SystemCapability.Multimedia.Media.Core"
]
public enum StateChangeReason {
    /**
     * State transition triggered by user behavior. It happens when a user or the client calls an API.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    User
    |
    /**
     * State transition caused by background system behavior. For example, if an application does not have the
     * permission of Media Controller, the application is forcibly suspended or stopped by the system when it switches
     * to the background.
     */
    @!APILevel[
        since: "26.1.0",
        syscap: "SystemCapability.Multimedia.Media.Core"
    ]
    Background
    | ...

    static func parse(value: Int32): StateChangeReason {
        // 底层 PlayerOperationReason：1=AUDIO_INTERRUPT, 2=USER_BACKGROUND, 3=CHECK_LIVE_DELAY_TIME
        // 约定：2 -> Background，其余 -> User（真机复核取值域后修正）
        if (value == 2) {
            StateChangeReason.Background
        } else {
            StateChangeReason.User
        }
    }
}
