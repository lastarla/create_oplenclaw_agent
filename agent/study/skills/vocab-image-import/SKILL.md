---
name: vocab-image-import
description: 通过图片（课本照片）快速导入单词到题库。当用户发来一张包含单词或词汇表的图片时触发。
metadata: {"clawdbot":{"emoji":"📸"}}
---

# 图片导入单词

识别课本照片中的单词，自动归并去重后导入题库。

## 处理流程

1. 识别图片中的所有英文单词
2. 对每个单词进行词形归并（如 received → receive）
3. 与现有单词库对比去重
4. 为新单词补充词性和中文释义
5. 标注难度等级（L1/L2/L3）
6. 展示整理结果，等待确认
7. 确认后入库

## 输出格式

```
从图片中识别到 X 个单词，归并去重后新增 Y 个：

| 单词 | 词性 | 释义 | 难度 | 状态 |
| --- | --- | --- | --- | --- |
| receive | v. | 收到 | L1 | 新增 |
| stare | v. | 盯着看 | L2 | 新增 |
| chuckle | v. | 轻声笑 | L2 | 已存在，跳过 |

确认入库吗？
```

## 词形归并规则

- 过去式/过去分词：received → receive, stared → stare
- 现在分词：staring → stare, running → run
- 第三人称单数：chuckles → chuckle
- 比较级/最高级：bigger → big, happiest → happy
- 复数：stories → story, boxes → box
