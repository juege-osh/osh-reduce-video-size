# 快速上手

这个项目是给你本地批量处理视频用的，重点是：

- 尽量缩小体积
- 尽量不明显降清晰度
- 更适合上传
- 输出日志尽量少，减少无意义 token

## 先给权限

```bash
chmod +x /Users/rengang/Documents/osh-reduce-video-size/bin/reduce-video
chmod +x /Users/rengang/Documents/osh-reduce-video-size/bin/batch-verify
chmod +x /Users/rengang/Documents/osh-reduce-video-size/examples/batch.sh
```

## 单个视频

### 高清优先

```bash
/Users/rengang/Documents/osh-reduce-video-size/bin/reduce-video \
  --input "/绝对路径/你的视频.mp4" \
  --mode hq
```

### 更省体积

```bash
/Users/rengang/Documents/osh-reduce-video-size/bin/reduce-video \
  --input "/绝对路径/你的视频.mp4" \
  --mode compact
```

### 只修上传结构，不重新编码

```bash
/Users/rengang/Documents/osh-reduce-video-size/bin/reduce-video \
  --input "/绝对路径/你的视频.mp4" \
  --mode copy
```

## 批量处理整个目录

```bash
/Users/rengang/Documents/osh-reduce-video-size/examples/batch.sh "/绝对路径/目录"
```

指定模式：

```bash
/Users/rengang/Documents/osh-reduce-video-size/examples/batch.sh "/绝对路径/目录" compact
```

## 最少日志输出

如果你只是想要结果，不想看中间那一大串进度：

```bash
/Users/rengang/Documents/osh-reduce-video-size/bin/reduce-video \
  --input "/绝对路径/你的视频.mp4" \
  --mode hq \
  --silent-progress
```

如果你还想顺手验证客观画质：

```bash
/Users/rengang/Documents/osh-reduce-video-size/bin/reduce-video \
  --input "/绝对路径/你的视频.mp4" \
  --mode hq \
  --silent-progress \
  --verify-quality
```

这时候通常只剩几行：

```text
[scan] xxx.mp4
[info] ...
[run ] ...
[done] ...
```

如果你要批量处理并且想让输出更适合 AI 工具继续读：

```bash
/Users/rengang/Documents/osh-reduce-video-size/bin/batch-verify \
  "/绝对路径/目录" \
  hq \
  --verify-quality
```

输出会是这种表格：

```text
status | file | source_mib | target_mib | reduced% | psnr | ssim
ok | lesson-01.mp4 | 137.49 | 44.16 | 67.88 | 43.65 | 0.986548
```

## 推荐怎么选

- 上传卡住，但文件不大：用 `copy`
- 想兼顾清晰度和体积：用 `hq`
- 平台限制更严，先求能传：用 `compact`

## 你现在这个视频的经验

像课程录屏这种素材，重新编码后文件通常会小很多，这不是异常。

原因是：

- 画面重复区域很多
- 编码器能更高效压缩静态内容
- 原始录屏文件不一定已经是最优码率

## 这次真实测试结论

已经拿一个本地真实 1080p 视频样本跑过：

- 原视频：`137.49 MiB`
- `hq` 输出：`44.11 MiB`
- 体积下降：`67.92%`
- 质量指标：`PSNR 43.66`，`SSIM 0.9866`

所以这个项目当前很适合做：

- 课程视频上传前压缩
- 屏幕录制视频减体积
- 给 AI 工具前先做批量压缩和简短摘要，减少 token 消耗
