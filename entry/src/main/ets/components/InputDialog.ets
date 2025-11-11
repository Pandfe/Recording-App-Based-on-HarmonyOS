/**
 * InputDialog.ets
 *
 * 描述：输入对话框组件
 * - 该组件用于在语言应用中提供一个简洁的文本输入对话框，主要用于修改音频文件名称
 * - 组件采用自定义对话框设计，提供输入框、取消和确认按钮，支持用户交互
 *
 * ---
 */

@CustomDialog
export struct InputDialog {
  /**
   * 对话框控制器
   * 用于控制对话框的显示和关闭
   */
  controller: CustomDialogController
  // 输入框中的初始文本，通常是当前音频文件的名称
  @Prop name: string = ''
  /**
   * 提交回调函数
   * 当用户点击确认按钮时触发，将新的名称传递给父组件
   * @param name 用户输入的新名称
   */
  onSubmit: (name: string) => void = () => {
  }

  build() {
    // 使用Column布局容器，垂直排列子元素
    Column({ space: 12 }) {
      // 对话框标题
      Text('修改名字：')
        .height(40)
        .fontWeight(500)

      // 文本输入框，使用双向绑定（$$）将输入值与name属性关联
      TextInput({ text: $$this.name })

      // 按钮行 - 包括取消和确认按钮
      Row({ space: 120 }) {
        // 取消按钮
        Text('取消')
          .fontWeight(500)
          .fontColor(Color.Green)
          .onClick(() => {
            this.controller.close()
          })
        // 确认按钮
        Text('确认')
          .fontWeight(500)
          .fontColor(Color.Blue)
          .onClick(() => {
            this.onSubmit(this.name)
          })
      }
      .width('100%')
      .height(40)
      .justifyContent(FlexAlign.Center)
    }
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .borderRadius(12)
    .width('80%')
    .backgroundColor(Color.White)

  }

}