/**
 * 权限管理工具类
 * 该文件提供了鸿蒙应用权限管理的相关功能，包括权限请求和权限设置页面的打开
 *
 * @module utils/Permission
 */

// 导入鸿蒙系统的权限控制相关API
import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit'

/**
 * 权限管理类
 * 提供静态方法用于处理应用权限相关操作
 */
export class Permission {
  /**
   * 请求用户授权应用权限
   * @param permissions - 需要请求的权限数组，如["ohos.permission.MICROPHONE"]
   * @returns 返回一个Promise，解析为布尔值，表示是否所有请求的权限都已被授予
   * - true: 所有权限都已被授予
   * - false: 至少有一个权限被拒绝
   */
  static async requestPermissions(permissions: Permissions[]) {
    // 获取应用上下文
    const ctx = getContext()
    // 创建权限管理器实例
    const mgr = abilityAccessCtrl.createAtManager()
    // 向用户请求权限，显示系统权限对话框
    const res = await mgr.requestPermissionsFromUser(ctx, permissions)
    // 检查所有请求的权限是否都已被授予
    // 使用every方法确保每个权限的状态都是PERMISSION_GRANTED
    return res.authResults.every(item => item === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED)
  }

  /**
   * 打开系统权限设置页面
   * 当用户拒绝权限请求后，可以通过此方法引导用户前往系统设置页面手动授予权限
   *
   * @param permissions - 需要在设置页面中显示的权限数组
   * @returns 返回一个Promise，解析为布尔值，表示用户从设置页面返回后权限的授予状态
   *     true，所有权限都已被授予
   *     false，至少有一个权限仍被拒绝
   */
  static async openPermissionSetting(permissions: Permissions[]) {
    // 获取应用上下文
    const ctx = getContext()
    // 创建权限管理器实例
    const mgr = abilityAccessCtrl.createAtManager()
    // 打开系统权限设置页面，并等待用户操作完成返回
    const res = await mgr.requestPermissionOnSetting(ctx, permissions)
    // 检查所有权限是否都已被授予
    return res.every(item => item === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED)
  }

}

