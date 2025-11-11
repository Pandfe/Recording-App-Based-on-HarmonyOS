/**
 * AudioView.ets
 *
 * 描述：音频列表视图组件
 * 该组件是录音应用的核心界面，负责展示所有录音列表，并提供录音、播放、编辑和删除等功能
 * 组件集成了录音控制器、音频播放器和自定义对话框，提供完整的音频管理体验
 *
 * ---
 */

// 导入数据库操作相关功能和音频数据项接口
import { audioDB, InterviewAudioItem } from '../utils/AudioDB'

// 导入音频列表项组件
import { AudioItemComp } from './AudioItemComp'

// 导入音频录制组件
import { AudioRecordComp } from './AudioRecordComp'

// 导入提示操作功能，用于显示Toast提示
import { promptAction } from '@kit.ArkUI'

// 导入输入对话框组件，用于编辑音频名称
import { InputDialog } from './InputDialog'

// 导入音频播放器组件
import { AudioPlayer } from './AudioPlayer'

@Component
export struct AudioView {

  build() {
  }
}