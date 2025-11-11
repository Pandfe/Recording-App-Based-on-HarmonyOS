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
    // 使用Stack布局容器，允许子组件堆叠显示
    Stack() {
      // 背景层 - 使用渐变色提升视觉效果
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F8F8F9')
        .linearGradient({
          angle: 180,
          colors: [['#F0F7FF', 0.0], ['#F8F8F9', 1.0]]
        })

      // 内容层 - 包含所有播放器UI元素
      Column({ space: 36 }) {
        // 顶部标题栏
        Row() {
          Text('正在播放')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({
          top: 20,
          bottom: 16
        })

        // 音频封面和信息区域
        Column({ space: 28 }) {
          // 音频封面 - 增加阴影和光晕效果
          Stack() {
            // 光晕效果 - 播放时有动画效果
            Circle()
              .width(170)
              .height(170)
              .fill('rgba(45, 140, 240, 0.1)')
              .opacity(this.playing ? 0.8 : 0.3)
              .animation({
                duration: 1500,
                curve: Curve.EaseInOut,
                iterations: -1,
                playMode: PlayMode.Alternate
              })
              .scale({
                x: this.playing ? 1.1 : 1,
                y: this.playing ? 1.1 : 1
              })

            // 封面背景 - 圆形浅蓝色背景
            Circle()
              .width(160)
              .height(160)
              .fill('#E8F4FF')

            // 封面图标 - 音频图标
            Image($r('app.media.ic_mine_audio'))
              .width(80)
              .height(80)
              .objectFit(ImageFit.Contain)
          }
          .animation({
            duration: 6000,
            curve: Curve.Linear,
            iterations: this.playing ? -1 : 0,
            playMode: PlayMode.Normal
          })
          .rotate({
            z: 1,
            angle: this.playing ? 360 : 0
          })

          // 音频名称 - 改进字体和间距
          Text(this.item.name)
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .textAlign(TextAlign.Center)
            .maxLines(2)
            .textOverflow({
              overflow: TextOverflow.Ellipsis
            })
            .margin({
              top: 8,
              bottom: 4
            })

          // 音频时长信息 - 改进显示格式
          Text(`总时长: ${this.formatTime(this.item.duration)}`)
            .fontSize(15)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
            .opacity(0.85)
        }
        .alignItems(HorizontalAlign.Center)
        .margin({
          top: 12,
          bottom: 12
        })

        // 进度条和时间显示区域
        Column({ space: 10 }) {
          // 进度条 - 优化进度条样式
          Slider({
            // 当前进度值
            value: this.value,
            // 最小值
            min: 0,
            // 最大值，如果总时长为0则默认为100
            max: this.total > 0 ? this.total : 100,
            // 步长
            step: 1,
            // 滑块样式
            style: SliderStyle.OutSet
          })
            .width('92%')
            // 显示提示
            .showTips(true)
            // 不显示步长标记
            .showSteps(false)
            // 轨道厚度
            .trackThickness(5)
            // 已选择部分颜色
            .selectedColor('#2D8CF0')
            // 轨道颜色
            .trackColor('rgba(45, 140, 240, 0.2)')
            .borderRadius(8)
            .onChange((value: number) => {
              // 拖动进度条时跳转到对应位置
              if (this.avPlayer) {
                this.avPlayer.seek(value)
              }
            })

          // 时间显示 - 改进字体和对比度
          Row() {
            // 当前播放时间
            Text(this.formatTime(this.value))
              .fontSize(14)
              .fontColor('#666666')
              .fontWeight(FontWeight.Regular)

            // 总时长
            Text(this.formatTime(this.total))
              .fontSize(14)
              .fontColor('#666666')
              .fontWeight(FontWeight.Regular)
          }
          .width('92%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({
            top: 4
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({
          top: 8,
          bottom: 8
        })

        // 控制按钮区域 - 只保留播放/暂停按钮，优化交互效果
        Column() {
          // 播放/暂停按钮
          Button({
            type: ButtonType.Circle
          }) {
            // 根据播放状态显示不同图标
            Image(!this.playing ? $r('sys.media.ohos_ic_public_play') : $r('sys.media.ohos_ic_public_pause'))
              .width(32)
              .height(32)
              .fillColor("#FFFFFF")
          }
          .width(72)
          .height(72)
          .backgroundColor('#2D8CF0')
          // 按下缩小提供视觉反馈
          .scale({
            x: this.isButtonPressed ? 0.92 : 1,
            y: this.isButtonPressed ? 0.92 : 1
          })
          .animation({
            duration: 100,
            curve: Curve.EaseOut
          })
          .shadow({
            radius: 16,
            color: 'rgba(45, 140, 240, 0.3)',
            offsetX: 0,
            offsetY: 4
          })

          .onClick(() => {
            // 点击按钮切换播放状态
            if (!this.playing) {
              // 开始播放
              this.startPlay()
            } else {
              // 停止播放
              this.stopPlay()
            }
          })
          .onTouch((event) => {
            // 触摸事件处理，提供按压反馈
            if (event.type === TouchType.Down) {
              // 按下时设置为按压状态
              this.isButtonPressed = true
            } else if (event.type === TouchType.Up) {
              // 抬起时恢复正常状态
              this.isButtonPressed = false
            }
          })
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .margin({
          top: 16
        })


      }
      .width('100%')
      .height('100%')
      .padding(20)
      .justifyContent(FlexAlign.SpaceBetween)

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(28)
    .shadow({
      radius: 20,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetX: 0,
      offsetY: 6
    })
    .onDisAppear(() => {
      // 组件消失时停止播放
      this.stopPlay()
    })
  }
}