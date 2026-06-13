# osh-reduce-video-size

一个面向本地批量处理的轻量视频压缩工具项目，目标是：

- 尽量缩小视频体积
- 尽量不明显降低清晰度
- 产出更适合上传的 `faststart` MP4
- 运行日志尽量简洁，减少无意义输出，间接减少和 AI 协作时的 token 消耗
- 支持单文件和批量目录处理
- 支持基础客观质量验证，避免“压小了但心里没底”

当前实现优先依赖系统里的 `ffmpeg` 和 `ffprobe`，不要求先装 Rust 才能使用。

## 这次实测结果

拿一个本地真实 1080p 课程类视频样本做了验证：

- 原视频：`137.49 MiB`
- `hq` 输出：`44.11 MiB`
- 体积下降：`67.92%`
- 客观质量指标：`PSNR 43.66`，`SSIM 0.9866`

这说明当前策略对“课程录屏、讲解视频、屏幕录制”这类素材是有效的：

- 文件能明显变小
- 肉眼观感通常不会出现明显下降
- 日志输出保持很短，适合和 AI 工具配合时减少 token 干扰

## 适合场景

- 课程录屏
- 教学视频
- 屏幕录制类 MP4 批量转码
- 上传前优化视频结构和体积

## 为什么这个项目能减少 token

视频转码真正消耗的是本机 CPU，不是 token。

真正会消耗 token 的通常是：

- 大段 `ffmpeg` 控制台日志
- 大段 `ffprobe` 原始 JSON
- 一次次手工排查时反复输出的信息

这个项目通过下面几种方式减少输出：

- 默认只打印一行级别的进度摘要
- 失败时才显示更详细错误
- 把常用参数固化到脚本和配置里，避免反复试命令
- 批量处理时只输出结果表格，不输出海量转码细节

## 目录结构

```text
bin/
  reduce-video
config/
  default.conf
examples/
  batch.sh
```

## 依赖

先确认本机有：

```bash
ffmpeg -version
ffprobe -version
```

如果命令不存在，可用 Homebrew 安装：

```bash
brew install ffmpeg
```

## 快速开始

给脚本执行权限：

```bash
chmod +x ./bin/reduce-video
chmod +x ./bin/batch-verify
chmod +x ./examples/batch.sh
```

### 1. 单文件处理

```bash
./bin/reduce-video \
  --input "/Users/rengang/Documents/私人/三小时入门java基础小课/D08WrapperDemo.mp4"
```

默认会在同目录输出：

```text
D08WrapperDemo.optimized.mp4
```

### 2. 指定输出文件

```bash
./bin/reduce-video \
  --input "/path/demo.mp4" \
  --output "/path/demo.upload.mp4"
```

### 3. 高清优先

```bash
./bin/reduce-video \
  --input "/path/demo.mp4" \
  --mode hq
```

### 4. 更省体积

```bash
./bin/reduce-video \
  --input "/path/demo.mp4" \
  --mode compact
```

### 5. 生成可验证摘要

```bash
./bin/reduce-video \
  --input "/path/demo.mp4" \
  --mode hq \
  --silent-progress \
  --verify-quality
```

示例输出：

```text
[done] target=44.11 MiB saved=93.38 MiB kept=32.08% reduced=67.92% file=/path/demo.optimized.mp4 quality(psnr=43.656836,ssim=0.986551)
```

### 6. 批量处理目录

```bash
./examples/batch.sh "/Users/rengang/Documents/私人/三小时入门java基础小课"
```

### 7. 批量生成低 token 表格摘要

```bash
./bin/batch-verify "/Users/rengang/Documents/私人/三小时入门java基础小课" hq --verify-quality
```

输出示例：

```text
status | file | source_mib | target_mib | reduced% | psnr | ssim
ok | lesson-01.mp4 | 137.49 | 44.16 | 67.88 | 43.65 | 0.986548
```

## 模式说明

- `copy`
  - 只重封装并移动 `moov` 到文件头
  - 不重新编码
  - 适合文件本身编码没问题，只是上传结构不友好
  - 如果原始文件已经超平台体积限制，这种模式通常不够

- `hq`
  - 高清优先
  - 使用较保守的 H.264 编码参数
  - 适合录屏课程、教程视频

- `compact`
  - 更省体积
  - 适合先保上传成功

## 客观质量验证

如果你不想只靠“看着还行”来判断，可以加：

```bash
--verify-quality
```

当前会输出两个常见指标：

- `PSNR`
- `SSIM`

对课程录屏、讲解视频这类素材来说，如果：

- `SSIM` 接近 `1`
- `PSNR` 在 `40+`

通常就已经说明压缩后观感比较稳。

## 默认策略

如果不指定 `--mode`，默认使用 `hq`。

原因：

- 对录屏类视频来说，`hq` 往往已经能明显减小体积
- 同时又不会像激进压缩那样把文件做得过小

## 查看帮助

```bash
./bin/reduce-video --help
```

## 输出示例

```text
[scan] D08WrapperDemo.mp4
[info] source=128.99 MiB duration=203.45s video=h264 audio=aac size=1920x1080
[run ] mode=hq output=D08WrapperDemo.optimized.mp4
[done] target=73.02 MiB saved=55.97 MiB kept=56.61% reduced=43.39% file=/path/D08WrapperDemo.optimized.mp4
```

## 建议

- 如果视频只是“上传卡住”，先试 `copy`
- 如果视频超平台限制，优先试 `hq`
- 如果平台限制更严，再试 `compact`
- 对课程录屏来说，没必要盲目追求和原文件同体积，关键是肉眼观感和上传稳定性

## 当前已经解决的几个实际问题

- 会先检查输入文件是否可被 `ffprobe` 正常解析，坏文件会直接失败退出
- 音视频流信息会分别识别，不再把编码信息打反
- 批量模式可以直接输出结果表格，避免大段 `ffmpeg` 日志刷屏
- 支持 JSON 摘要，后续方便接 AI 工作流或别的自动化

## 这个项目还可以怎么继续丰富

- 增加“目标平台预设”，比如飞书、企业微信、知识库、课程后台上传限制
- 增加“按目标体积自动二次压缩”的模式，而不是只靠固定参数
- 增加截图抽帧对比，帮助更直观看清压缩前后差异
- 增加对 `hevc` / `av1` / `videotoolbox` 的策略选择，兼顾速度和体积
- 增加批量结果 CSV/JSON 导出，方便给 AI 或工作流系统进一步处理
