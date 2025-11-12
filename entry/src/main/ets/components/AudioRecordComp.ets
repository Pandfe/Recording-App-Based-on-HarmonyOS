/**
 * 音频录制组件模块
 * 该文件提供了录音功能的UI界面和录音逻辑实现
 *
 * @module components/AudioRecordComp
 */

// 导入媒体相关API，用于录音功能
import { media } from '@kit.MediaKit'
// 导入文件IO相关API，用于文件操作
import { fileIo } from '@kit.CoreFileKit'
// 导入音频数据模型
import { InterviewAudioItem } from '../utils/AudioDB'

import dayjs from 'dayjs'


@Component
export struct AudioRecordComp {
  // 底部高度，用于适配不同设备底部安全区域
  @StorageProp('bottomHeight') bottomHeight: number = 0

  // 录音器实例
  avRecorder?: media.AVRecorder

  // 文件描述符
  fd?: number

  // 录音文件路径
  filePath?: string

  // 定时器ID：用于定期获取音量振幅
  timer?: number

  // 当前音量振幅，用于显示音波效果
  @State maxAmplitude: number = 0

  // 是否正在录音状态
  @State isRecording: boolean = false

  // 录音开始时间戳
  startTime = 0

  /**
   * 开始录音
   * 初始化录音器并开始录制音频
   */
  async startRecord() {
    // 记录开始时间
    this.startTime = Date.now()
    // 设置录音状态为true
    this.isRecording = true

    // 1. 准备一个文件接收录音
    const ctx = getContext(this)
    // 使用时间戳创建唯一文件名
    const filePath = ctx.filesDir + '/' + Date.now() + '.m4a'
    this.filePath = filePath
    // 创建文件并获取文件描述符
    const file = fileIo.openSync(filePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE)
    this.fd = file.fd

    // 2. 准备录音配置对象
    const config: media.AVRecorderConfig = {
      // 配置音频源为麦克风
      audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
      profile: {
        // 音频比特率
        audioBitrate: 100000,
        // 音频声道数
        audioChannels: 1,
        // 音频编码格式，当前只支持aac
        audioCodec: media.CodecMimeType.AUDIO_AAC,
        // 音频采样率
        audioSampleRate: 48000,
        // 封装格式，当前只支持m4a
        fileFormat: media.ContainerFormatType.CFT_MPEG_4A
      },
      // 使用文件描述符作为输出目标
      url: `fd://${file.fd}`
    }

    // 3. 开始录制
    // 创建录音器实例
    const avRecorder = await media.createAVRecorder()
    // 准备录音器
    await avRecorder.prepare(config)
    // 开始录音
    await avRecorder.start()
    this.avRecorder = avRecorder

    // 4. 每100ms获取一下声音振幅，用于更新UI显示
    this.timer = setInterval(async () => {
      this.maxAmplitude = await avRecorder.getAudioCapturerMaxAmplitude()
    }, 100)
  }

  /**
   * 停止录音
   * 结束录音并保存录音文件
   */
  async stopRecord() {
    // 设置录音状态为false
    this.isRecording = false
    if (this.avRecorder) {
      // 清除定时器
      clearInterval(this.timer)
      // 停止录音
      await this.avRecorder.stop()
      // 释放录音器资源
      await this.avRecorder.release()
      // 关闭文件
      fileIo.closeSync(this.fd)
      // 重置音量振幅
      this.maxAmplitude = 0

      // 获取文件大小
      const filesize = fileIo.statSync(this.filePath).size

      // 创建录音数据对象并通过回调函数返回
      this.onEnd({
        // ID为null，表示新录音
        id: null,
        // 使用当前时间作为默认名称
        name: dayjs().format('YYYY年MM月DD日 HH:mm:ss'),
        // 文件路径
        path: this.filePath!,
        // 计算录音时长
        duration: Date.now() - this.startTime,
        // 文件大小
        size: filesize,
        // 创建时间
        create_time: Date.now()
      })
    }
  }

  /**
   * 录音完成回调函数
   * 由父组件提供实现，用于处理新录音数据
   */
  onEnd = (newItem: InterviewAudioItem) => {
    // 默认为空实现，由父组件覆盖
  }


  build() {
    // 录音组件容器
    Stack({
      alignContent: Alignment.Top
    }) {
      // 背景层 - 使用渐变色提升视觉效果
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F7FA')
        .linearGradient({
          // 渐变角度
          angle: 180,
          // 渐变色值和位置
          colors: [['#F0F7FF', 0.0], ['#F5F7FA', 1.0]]
        })

      // 内容层
      Column({
        space: 16
      }) {
        // 录音状态提示文本
        Text(this.isRecording ? '正在录音...' : '点击按钮开始录音')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.isRecording ? '#2D71C5' : '#666666')
          .opacity(this.isRecording ? 1 : 0.8)
          .animation({
            duration: 300,
            curve: Curve.EaseInOut
          })

        // 音波显示组件
        AudioBoComp({ maxAmplitude: this.maxAmplitude })
          .margin({
            top: 10,
            bottom: 16
          })


        // 录音按钮区域
        Stack() {
          // 按钮光晕效果 - 仅在录音时显示
          if (this.isRecording) {
            Circle()
              .width(80)
              .height(80)
              .fill('rgba(45, 113, 197, 0.2)')
              .animation({
                duration: 1500,
                curve: Curve.EaseInOut,
                iterations: -1, // 无限循环
                playMode: PlayMode.Alternate // 交替模式
              })
              .scale({
                x: 1.2,
                y: 1.2
              })
          }

          // 录音按钮
          Row() {
            Image($r('sys.media.ohos_ic_public_voice'))
              .width(26)
              .aspectRatio(1)
              .fillColor("#ffffff")
          }
          .width(60)
          .height(60)
          .justifyContent(FlexAlign.Center)
          .borderRadius(30)
          .backgroundColor(this.isRecording ? '#2D71C5' : '#333333')
          .shadow({
            radius: 12,
            color: 'rgba(0, 0, 0, 0.15)',
            offsetX: 0,
            offsetY: 2
          })
          .scale({
            x: this.isRecording ? 0.95 : 1,
            y: this.isRecording ? 0.95 : 1
          })
          .animation({
            duration: 200,
            curve: Curve.EaseOut
          })
          .onClick(() => {
            if (!this.isRecording) {
              // 开始录音
              this.startRecord()
            } else {
              // 停止录音
              this.stopRecord()
            }
          })
          .gesture(
            LongPressGesture()
              .onAction(() => {
                if (!this.isRecording) {
                  // 开始录音
                  this.startRecord()
                }
              })
              .onActionEnd(() => {
                if (this.isRecording) {
                  // 停止录音
                  this.stopRecord()
                }
              })
          )
        }
        .margin({
          bottom: 10
        })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .padding({
        top: 20,
        bottom: 20,
        left: 40,
        right: 40
      })

    }
    .width('100%')
    .height(280)
    .borderRadius(20)
    .shadow({
      radius: 16,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }
}

/**
 * 音波显示组件
 * 根据音量振幅显示动态音波效果
 */
@Component
export struct AudioBoComp {
  // 音量振幅值，使用@Prop接收并用@Watch监听变化
  @Prop @Watch('onChange') maxAmplitude: number
  // 振幅百分比，用于控制音波高度
  @State per: number = 0
  // 音波颜色数组，从深到浅的蓝色渐变
  @State barColors: string[] = ['#2d&1C5', '#4285F4', '#5E97F6', '#7BAAF7', '#9BBFF8']

  /**
   * 监听振幅变化并更新显示
   */
  onChange() {
    // 使用动画过渡
    animateTo({
      duration: 100
    }, () => {
      // 根据振幅值计算显示百分比
      if (this.maxAmplitude < 50) {
        // 低于阈值视为静音
        this.per = 0;
      } else if (this.maxAmplitude > 20000) {
        // 高于阈值视为最大音量
        this.per = 1;
      } else {
        // 线性映射到0-1范围
        this.per = this.maxAmplitude / 20000;
      }
    });
  }

  build() {
    Stack() {
      // 背景圆形
      Circle()
        .width('90%')
        .height('90%')
        .fill('rgba(45, 113, 197, 0.05)')
        .opacity(this.per > 0.1 ? 0.8 : 0.3)
        .animation({
          duration: 300,
          curve: Curve.EaseInOut
        })

      // 音波显示 - 圆形布局
      Row({ space: 4 }) {
        // 创建24个音波条
        ForEach(Array.from<number>({ length: 24 }).map((_, i) => i), (index: number) => {
          Column()
            .width(4)
            // 高度根据振幅和正弦函数计算，产生波浪效果
            .height(this.per * 150 * (0.3 + 0.7 * Math.sin(index / 3.8)))
            // 颜色根据振幅选择
            .backgroundColor(this.barColors[Math.min(Math.floor(this.per * 5), 4)])
            .borderRadius(2)
            .animation({
              duration: 200,
              curve: Curve.EaseOut
            })
        })
      }
      .width('80%')
      .height('80%')
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height(90)
    .backgroundColor('transparent')
  }
}