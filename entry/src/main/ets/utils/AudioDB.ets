/**
 * 音频数据库管理模块
 * 该文件提供了录音数据的存储和管理功能，使用鸿蒙关系型数据库进行数据持久化
 *
 * @module utils/AudioDB
 */

// 导入鸿蒙关系型数据库相关API
import { relationalStore, ValuesBucket } from '@kit.ArkData'

/**
 * 录音项数据模型接口
 * 定义了录音数据的结构，继承自ValuesBucket以便与数据库操作兼容
 */
export interface InterviewAudioItem extends ValuesBucket {
  // 录音ID，主键，自增长，新建时为null
  id: number | null
  // 录音名称
  name: string
  // 录音文件存储路径
  path: string
  // 录音时长（毫秒）
  duration: number
  // 文件大小（字节）
  size: number
  // 创建时间戳
  create_time: number
}

/*
 * 音频数据库管理类
 * 提供录音数据的CRUD（创建、读取、更新、删除）操作
 */
export class AudioDB {
  // 数据表名
  tableName = 'interview_audio'
  // 数据库实例
  store?: relationalStore.RdbStore

  /**
   * 创建并初始化数据库
   * 如果数据表不存在，则创建表结构
   */
  async createStore() {
    // 获取数据源实例，设置数据库名称和安全级别
    this.store = await relationalStore.getRdbStore(getContext(this), {
      name: 'interview.db',
      securityLevel: relationalStore.SecurityLevel.S1
    })

    // 执行SQL创建表（如果不存在）
    this.store.executeSql(
      `CREATE TABLE IF NOT EXISTS ${this.tableName} (
        id INTEGER PRIMARY KEY AUTOINCREMENT, /* 自增主键 */
        name TEXT NOT NULL, /* 录音名称 */
        path TEXT NOT NULL, /* 文件路径 */
        duration INTEGER NOT NULL, /* 时长（毫秒）*/
        size INTEGER NOT NULL, /* 大小（字节）*/
        create_time INTEGER NOT NULL /* 创建时间戳 */
    )`
    )
  }

  /**
   * 添加新的录音记录
   * @param newItem - 要添加的录音数据对象
   */
  add(newItem: InterviewAudioItem) {
    // 插入数据并获取结果
    const res = this.store?.insertSync(this.tableName, newItem)
    // 如果插入失败，显示错误提示
    if (!res) {
      AlertDialog.show({
        message: '新增失败'
      })
    }
  }

  /**
   * 获取所有录音数据
   *
   * @returns 录音数据对象数组
   */
  getAllData() {
    // 创建查询条件对象，不设置查询条件表示查询所有记录
    const predicates = new relationalStore.RdbPredicates(this.tableName)
    // 执行查询
    const res = this.store?.querySync(predicates)
    // 用于存储查询结果的数组
    const list: InterviewAudioItem[] = []
    // 遍历结果集
    while (res?.goToNextRow()) {
      // 获取当前行数据并转换为InterviewAudioItem类型
      let row = res.getRow() as InterviewAudioItem
      // 添加到结果数组
      list.push(row)
    }

    // 关闭结果集，释放资源
    res?.close()
    // 返回查询结果
    return list
  }

  /**
   * 更新录音数据
   *
   * @param newItem - 包含更新内容的录音数据对象（必须包含id字段）
   */
  update(newItem: InterviewAudioItem) {
    // 创建查询条件，根据id精确匹配
    const pre = new relationalStore.RdbPredicates(this.tableName)
    pre.equalTo('id', newItem.id)

    // 执行更新操作
    const res = this.store?.updateSync(newItem, pre)

    // 如果更新失败，显示错误提示
    if (!res) {
      AlertDialog.show({
        message: '修改失败'
      });
    }
  }

  /**
   * 根据ID删除录音记录
   *
   * @param id - 要删除的录音ID
   */
  deleteByID(id: number) {
    // 创建查询条件，根据id精确匹配
    const pre = new relationalStore.RdbPredicates(this.tableName)
    pre.equalTo('id', id)

    // 执行删除操作
    const res = this.store?.deleteSync(pre)

    // 如果删除失败，显示错误提示
    if (!res) {
      AlertDialog.show({
        message: '删除失败'
      });
    }
  }

}

/**
 * 导出AudioDB单例实例
 * 应用中使用此实例进行数据操作，确保数据一致性
 */
export const audioDB = new AudioDB()
