/**
 * AudioPlayer.ets
 *
 * 描述：音频播放器组件
 * 该组件用于在录音应用中播放音频文件，提供播放控制、进度显示和时间显示等功能
 *
 * ---
 */

// 导入媒体相关功能，用于音频播放
import { media } from '@kit.MediaKit'
// 导入文件IO相关功能，用于读取音频文件
import { fileIo } from '@kit.CoreFileKit'
// 导入音频数据项接口，用于定义组件接收的数据结构
import { InterviewAudioItem } from '../utils/AudioDB'

@Component
export struct AudioPlayer {
  // 当前是否正在播放音频
  @State playing: boolean = false

  // 音频项数据，包含音频的路径、名称、时长等信息
  @Prop item: InterviewAudioItem = {} as InterviewAudioItem

  // 音频播放器实例，用于控制音频的播放、暂停、停止等操作
  avPlayer?: media.AVPlayer

  // 音频总时长（毫秒）
  @State total: number = 0

  // 当前播放位置（毫秒）
  @State value: number = 0

  // 播放按钮是否被压下，用于提供视觉反馈
  @State isButtonPressed: boolean = false

  /**
   * 格式化时间为 mm:ss 格式
   * @param milliseconds 毫秒时间
   * @returns 格式化后的时间字符串，如"03:45"
   */
  formatTime(milliseconds: number): string {
    const totalSeconds = Math.floor(milliseconds / 1000)
    const minutes = Math.floor(totalSeconds / 60)
    const seconds = totalSeconds % 60
    // 使用padStart确保分钟和秒数都是两位数
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`
  }

  /**
   * 开始播放音频
   * 创建AVPlayer实例，设置音频源，并开始播放
   */
  async startPlay() {
    try {
      // 打开音频文件
      const file = fileIo.openSync(this.item.path, fileIo.OpenMode.READ_ONLY)
      // 创建音频播放器
      const avPlayer = await media.createAVPlayer()

      // 监听播放器状态变化
      avPlayer.on('stateChange', state => {
        if (state === 'initialized') {
          // 初始化完成后准备播放
          avPlayer.prepare()
        } else if (state === 'prepared') {
          // 准备完成后开始播放
          // 设置循环播放
          avPlayer.loop = true
          // 获取音频总时长
          this.total = avPlayer.duration
          // 开始播放
          avPlayer.play()
        }
      })


      // 监听播放时间更新
      avPlayer.on('timeUpdate', (time) => {
        // 更新当前播放位置
        this.value = time
      })
      // 设置音频源为文件描述符
      avPlayer.url = `fd://${file.fd}`
      this.avPlayer = avPlayer
      // 更新播放状态
      this.playing = true
    } catch (e) {
      // 错误处理
      console.error('startPlay', JSON.stringify(e))
    }
  }

  /**
   * 停止播放音频
   * 停止AVPlayer实例，释放资源
   */
  stopPlay() {
    if (this.avPlayer) {
      // 停止播放
      this.avPlayer.stop()
      // 释放资源
      this.avPlayer.release()
      // 更新播放状态
      this.playing = false
    }
  }

  /**
   * 组件即将出现时的生命周期函数
   * 如果之前在播放，则停止播放
   */
  aboutToAppear(): void {
    if (this.playing) {
      this.stopPlay()
    }
  }

  build() {
  }
}