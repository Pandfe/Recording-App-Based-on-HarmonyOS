/**
 * 录音宝应用主页面
 * 该文件是应用的入口页面，负责权限管理和主界面展示
 *
 * @module pages/Index
 */

// 导入UI交互和路由相关API
import { promptAction, router } from '@kit.ArkUI'
// 导入权限相关API
import { Permissions } from '@kit.AbilityKit'
// 导入音频视图组件
import { AudioView } from '../components/AudioView'
// 导入权限管理工具类
import { Permission } from '../utils/Permission'

@Entry
@Component
struct Index {
  /**
   * 应用需要请求的权限列表
   * 当前仅需要麦克风权限用于录音功能
   */
  permissions: Permissions[] = ['ohos.permission.MICROPHONE']

  /**
   * 权限提示对话框配置
   * 当用户拒绝权限时，显示此对话框引导用户前往设置页面授权
   */
  confirmConfig: promptAction.ShowDialogOptions = {
    title: '温馨提示',
    message: '未授权使用麦克风将无法使用该录音功能，是否前往设置进行授权？',
    buttons: [
      {
        text: '离开',
        color: '#ccc'
      },
      {
        text: '去授权',
        color: '#000'
      }
    ]
  }


  /**
   * 请求应用所需权限
   * 实现权限申请流程，包括首次申请和引导用户前往设置页面
   */
  async getPermission() {
    // 首次申请授权
    const isAgree = await Permission.requestPermissions(this.permissions)
    if (isAgree) {
      // 用户同意授权，直接返回继续使用应用
      return
    }

    // 用户拒绝授权，显示提示对话框
    const date = await promptAction.showDialog(this.confirmConfig)
    if (date.index === 0) {
      // 用户选择"离开"，返回上一页面（实际效果是退出应用）
      router.back()
      return
    }

    // 用户选择"去授权"，拉起系统设置页面进行二次授权
    const result = await Permission.openPermissionSetting(this.permissions)
    if (!result) {
      // 用户在设置页面仍然拒绝授权，返回上一页面（退出应用）
      router.back()
    }

    // 如果用户授权成功，继续使用应用

  }

  /**
   * 页面显示生命周期回调
   * 当页面显示时触发，用于初始化页面状态
   */
  onPageShow(): void {
    // 页面显示时请求所需权限
    this.getPermission()
  }


  build() {
    // 使用垂直布局容器
    Column() {
      // 应用标题
      Text('录音宝')
        .fontSize(20)
        .fontWeight(700)
        .margin({
          bottom: 10
        })

      // 音频视图组件，包含录音列表和录音控制
      AudioView()
        .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }
}