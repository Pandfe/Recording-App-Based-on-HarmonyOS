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
  // 音频列表数据，包含所有录音项
  @State list: InterviewAudioItem[] = []

  /**
   * 组件即将出现时的生命周期函数
   * 初始化数据库并加载所有音频数据
   */
  async aboutToAppear() {
    // 创建并打开数据库
    await audioDB.createStore()
    // 获取所有音频数据
    this.list = audioDB.getAllData()
  }

  // 控制是否显示音频播放器覆盖层
  @State isShow: boolean = false

  /**
   * @Builder 装饰器
   * 定义音频播放器构建器，用于创建播放器覆盖层
   */
  @Builder
  PlayerBuilder() {
    Column() {
      // 传入当前选中的音频项
      AudioPlayer({ item: this.currentItem })
    }
  }


  build() {
    Column() {
      // 音频列表区域
      Column() {
        List({
          space: 8,
          initialIndex: 0
        }) {
          // 遍历音频列表数据
          ForEach(this.list, (item: InterviewAudioItem) => {
            ListItem() {
              // 音频列表项组件
              AudioItemComp({
                item: item
              })
            }
            // 添加滑动操作，显示编辑和删除按钮
            .swipeAction({
              end: this.ListItemSwiperBuilder(item)
            })
            // 点击列表项时显示播放器
            .onClick(() => {
              // 设置当前选中的音频项
              this.currentItem = item
              // 显示播放器覆盖层
              this.isShow = true
            })
          })
        }
        .width('100%')
        .height('100%')
        .listDirection(Axis.Vertical)
        .scrollBar(BarState.Auto)
        // 添加边缘效果
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .layoutWeight(1)

      // 音频录制组件
      AudioRecordComp({
        // 录音结束回调函数
        onEnd: (newItem: InterviewAudioItem) => {
          // 添加新录音到数据库
          audioDB.add(newItem)
          // 刷新列表数据
          this.list = audioDB.getAllData()
        }
      })
    }
    .width('100%')
    .height('100%')
    // 绑定内容覆盖层，用于显示音频播放器
    .bindContentCover($$this.isShow, this.PlayerBuilder())
  }
  /**
   * 当前选中的音频项
   */
  currentItem: InterviewAudioItem = {} as InterviewAudioItem

  /**
   * 编辑对话框控制器
   * 用于显示和控制音频名称编辑对话框
   */
  dialog = new CustomDialogController({
    builder: InputDialog({
      // 传入当前音频名称
      name: this.currentItem.name,
      // 提交回调函数
      onSubmit: (name) => {
        // 更新音频名称
        this.currentItem.name = name
        // 更新数据库
        audioDB.update(this.currentItem)
        // 刷新列表数据
        this.list = audioDB.getAllData()
        // 关闭对话框
        this.dialog.close()
      }
    }),
    // 使用自定义样式
    customStyle: true
  })

  // 定义按钮按压状态，用于提供视觉反馈
  @State editPressed: boolean = false
  @State deletePressed: boolean = false

  /**
   * 删除对话框控制器
   * 用于显示和控制删除确认对话框
   */
  deleteConfirmDialog = new CustomDialogController({
    // 使用删除确认对话框构建器
    builder: this.DeleteConfirmDialogBuilder,
    // 使用自定义样式
    customStyle: true,
    // 居中对齐
    alignment: DialogAlignment.Center
  })

  /**
   * @Builder 装饰器
   * 定义删除确认对话框构建器
   */
  @Builder
  DeleteConfirmDialogBuilder() {
    Column() {
      // 对话框标题
      Text('确认删除')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({
          top: 20,
          bottom: 16
        })
      // 对话框内容
      Text('确定要删除这条录音吗？')
        .fontSize(16)
        .fontColor('#666666')
        .margin({
          bottom: 24
        })
      // 按钮行
      Row({ space: 20 }) {
        // 取消按钮
        Button('取消')
          .fontColor('#333333')
          .backgroundColor('#F0F0F0')
          .width(120)
          .height(40)
          .borderRadius(8)
          .onClick(() => {
            // 关闭对话框
            this.deleteConfirmDialog.close()
          })
        // 确认按钮
        Button('确认')
          .fontColor('#FFFFFF')
          .backgroundColor('#FF0033')
          .width(120)
          .height(40)
          .borderRadius(8)
          .onClick(() => {
            // 从数据库删除音频
            audioDB.deleteByID(this.currentItem.id!)
            // 刷新列表数据
            this.list = audioDB.getAllData()
            // 关闭对话框
            this.deleteConfirmDialog.close()
            // 显示删除成功提示
            promptAction.showToast({
              message: '删除成功',
              duration: 2000,
              bottom: '70%'
            })
          })
      }
      .margin({
        bottom: 20
      })
    }
    .width('80%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
  }

  /**
   * 定义列表项滑动操作构建器
   */
  @Builder
  ListItemSwiperBuilder(item: InterviewAudioItem) {
    Row({ space: 12 }) {
      // 编辑按钮
      Text('编辑')
        .actionButton('#30bad8')
        .scale({
          x: this.editPressed ? 0.95 : 1,
          y: this.editPressed ? 0.95 : 1
        })
        // 不透明度
        .opacity(this.editPressed ? 1 : 0.9)
        .animation({
          duration: 100,
          curve: Curve.EaseOut
        })
        .shadow({
          radius: 0,
          color: 'rgba(48,186,216,0.3)',
          offsetX: 0,
          offsetY: 2
        })
        .onClick(() => {
          // 设置当前选中的音频项
          this.currentItem = item;
          // 打开编辑对话框
          this.dialog.open();
        })
        .onTouch((event) => {
          if (event.type === TouchType.Down) {
            this.editPressed = true;
          } else if (event.type === TouchType.Up) {
            this.editPressed = false;
          }
        });

      // 删除按钮
      Text('删除')
        .actionButton('#ff0033')
        .scale({
          x: this.deletePressed ? 0.95 : 1,
          y: this.deletePressed ? 0.95 : 1
        })
        .opacity(this.deletePressed ? 1 : 0.9)
        .animation({
          duration: 100,
          curve: Curve.EaseOut
        })
        .shadow({
          radius: 0,
          color: 'rgba(255,0,51,0.3)',
          offsetX: 0,
          offsetY: 2
        })
        .onClick(() => {
          // 设置当前选中的音频项
          this.currentItem = item;
          // 打开删除确认对话框
          this.deleteConfirmDialog.open();
        })
        .onTouch((event) => {
          if (event.type === TouchType.Down) {
            this.deletePressed = true;
          } else if (event.type === TouchType.Up) {
            this.deletePressed = false;
          }
        });
    }
    .height('100%')
    .padding({ right: 8 })
    .justifyContent(FlexAlign.Center);
  }
}

/**
 * 拓展text组件，添加actionbutton样式
 * 用于创建统一风格的操作按钮
 */
@Extend(Text)
function actionButton(color: ResourceColor) {
  .width(70)
  .height(70)
  .backgroundColor(color)
  .textAlign(TextAlign.Center)
  .fontColor('#ffffff')
  .fontSize(16)
  .fontWeight(FontWeight.Medium)
  .borderRadius(12)
  .opacity(0.9);
}