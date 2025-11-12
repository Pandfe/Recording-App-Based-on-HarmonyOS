/**
 * AudioItemComp.ets
 *
 * 描述：音频列表项组件
 * 该组件用于在录音应用中展示单个音频记录项，包括音频名称、时长和大小等信息
 * 组件采用卡片式设计，具有按压反馈效果，提供良好的用户交互体验
 */

// 导入音频数据项接口，用于定义组件接收的数据结构
import { InterviewAudioItem } from '../utils/AudioDB'

@Component
export struct AudioItemComp {
  /**
   * @Prop 装饰器
   * 定义从父组件接收的属性，当父组件中对应属性变化时会同步更新
   * item: 音频项数据，包含音频的名称、时长、大小等信息
   */
  @Prop
  item: InterviewAudioItem = {} as InterviewAudioItem

  /**
   * @State 装饰器
   * 定义组件内部状态，当状态发生变化时会触发UI重新渲染（数据驱动视图）
   * isPressed: 表示当前组件是否处于按压状态
   */
  @State isPressed: boolean = false

  build() {
    // 使用Stack布局容器，允许子组件堆叠显示
    Stack() {
      // 背景层 - 提供基础卡片背景
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F5F7FA')
        .borderRadius(16)
        .opacity(this.isPressed ? 0.9 : 1)

      // 内容层 - 展示音频信息
      Row({ space: 16 }) {
        // 图标容器 - 使用Stack实现图标与背景的叠加效果
        Stack() {
          // 图标背景 - 圆形浅蓝色背景
          Circle()
            .width(56)
            .height(56)
            .fill('#E8F4FF')

          // 图标 - 音频图标
          Image($r('app.media.ic_mine_audio'))
            .width(32)
            .height(32)
            .objectFit(ImageFit.Contain)
        }

        // 文本内容区域 - 展示音频名称和详细信息
        Column({ space: 8 }) {
          // 音频名称文本
          Text(this.item.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 音频详细信息行 - 包含时长和大小
          Row({ space: 24 }) {
            // 时长信息
            Row({ space: 4 }) {
              Text('时长')
                .fontSize(14)
                .fontColor('#666666')
              Text(`${(this.item.duration / 1000).toFixed(0)}秒`)
                .fontSize(14)
                .fontColor('#2D8CF0')
                .fontWeight(FontWeight.Medium)
            }

            // 大小信息
            Row({ space: 4 }) {
              Text('大小')
                .fontSize(14)
                .fontColor('#666666')
              Text(`${(this.item.size / 1000).toFixed(0)}KB`)
                .fontSize(14)
                .fontColor('#19BE6B')
                .fontWeight(FontWeight.Medium)
            }
          }
          .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .alignSelf(ItemAlign.Center)
      }
      .width('100%')
      .height('100%')
      .padding(16)
    }
    .width('100%')
    .height(88)
    .margin({ bottom: 12 })
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetX: 0,
      offsetY: 2
    })
    .scale({
      x: this.isPressed ? 0.98 : 1,
      y: this.isPressed ? 0.98 : 1
    })
    .animation({
      duration: 200,
      curve: Curve.EaseOut
    })
    // 长按手势 - 用于识别长按操作
    // .gesture(
    //   LongPressGesture({
    //     repeat: true
    //   })
    //     .onAction(() => {
    //       // 长按时设置为按压状态
    //       this.isPressed = true
    //     })
    //     .onActionEnd(() => {
    //       // 长按结束时恢复正常状态
    //       this.isPressed = false
    //     })
    // )

    // 平移手势 - 用于识别滑动操作
    // .gesture(
    //   PanGesture()
    //     .onActionStart(() => {
    //       // 滑动开始时设置为按压状态
    //       this.isPressed = true
    //     })
    //     .onActionEnd(() => {
    //       // 滑动结束时恢复正常状态
    //       this.isPressed = false
    //     })
    // )
  }
}