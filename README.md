# NoSpatialAudio — 关闭系统空间音频注入 dylib

给果多 GuoDuo（或任何 AVPlayer 视频 App）注入后，强制声明 bypassed 空间体验：
AirPods 输出普通立体声、无头部追踪，不依赖控制中心开关。

## 云端编译
1. 在 GitHub 新建一个空仓库（私有即可）
2. 把本目录全部文件推上去（`NoSpatialAudio.m` + `.github/workflows/build.yml`）
3. Actions 页手动 Run workflow（或 push 后自动跑）
4. 在 run 的 Artifacts 下载 `NoSpatialAudio.dylib`

## 注入果多
- 全能签：导入果多 IPA → 签名选项里「注入 dylib / 插件」选 NoSpatialAudio.dylib → 用你的 P12 签名安装
- 或 Sideloadly：Advanced options → Inject dylibs 选该文件

## 验证
戴 AirPods 播放任意剧集，转头声音不跟随、无空间混响即生效。
想恢复空间音频：不注入 dylib 重新签名安装即可。

## 说明
- hook 点：`AVPlayerItem.allowedAudioSpatializationFormats=0`、
  `AVPlayer/AVAudioSession.intendedSpatialAudioExperience=.bypassed`
- iOS 15+；低版本 API 不存在时自动跳过，不影响播放
- 未在 iOS 27.3.1 实机验证；若无效，把果多播放时的日志/现象发回再调整 hook 点
