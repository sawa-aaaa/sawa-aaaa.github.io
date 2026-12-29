# SAWA的博客

基于 Hugo 的个人博客，采用 A 岛论坛风格（暗色背景、宋体、蓝色链接、帖子串列表）。
源码托管在 GitHub 公开仓库，通过 GitHub Actions 自动构建并发布到 GitHub Pages。

- 线上地址：https://sawa-aaaa.github.io/
- 仓库地址：https://github.com/sawa-aaaa/sawa-aaaa.github.io
- 部署分支：`main`（每次 push 自动部署）

---

## 目录结构

```text
content/
  posts/          文章（Markdown）
  tags/           标签索引页
  categories/     分类索引页
layouts/          页面模板
assets/css/       样式（forum.css）
static/           favicon 等静态文件
hugo.toml         站点配置与文案
sync.bat           双击一键同步到 GitHub
sync.ps1           同步脚本（构建检查、提交、推送）
.github/workflows/deploy.yml   GitHub Pages 自动部署
```

主题 PaperMod 的子模块仍留在 `themes/PaperMod`，但现在已经不使用，页面模板全部在 `layouts/` 中。

---

## 更新一篇文章

### 修改已有文章

直接编辑 `content/posts/` 下的文件，例如：

```text
content/posts/2026-12-25.md
```

文章顶部的 `+++` 之间是 front matter，下面是正文。

写正文时，**段落之间要空一行**；如果每段只有单个换行，Hugo 会把它们合并成同一段。

本地草稿放在 `drafts-local/`，该目录已被 `.gitignore` 忽略，不会同步到 GitHub；需要发布时再移进 `content/posts/`。

### 新建文章

```powershell
cd C:\Users\35034\sawa-blog
hugo new content posts/my-new-post.md
```

会生成类似下面的文件：

```toml
+++
date = '2026-12-25T10:00:00+08:00'
draft = true
title = 'My New Post'
+++
```

改成正式文章：

```toml
+++
date = '2026-12-25T10:00:00+08:00'
draft = false
title = '文章标题'
tags = ['随笔', '技术']
categories = ['杂谈']
description = '一句话摘要，给搜索引擎和分享卡片用。'
+++

正文从这里开始……

## 二级标题

……
```

各字段说明：

- `draft`：`true` 是草稿，不会发布；`false` 才会发布。注意它只控制 Hugo 是否发布，不会阻止文件同步到 GitHub
- `title`：文章标题
- `date`：日期时间，影响排序
- `tags`：文章标签，同时决定右上角的标签导航
- `categories`：文章分类（可选），显示在文章信息行里
- `description`：摘要，可选，不显示在页面上，只写入 meta 标签
- 文件名：决定文章网址。例如 `my-new-post.md` 对应 `/posts/my-new-post/`，建议用英文和短横线，不要用中文文件名

写文章支持的 Markdown 语法（标题、列表、表格、代码块、脚注、图片、定义列表等）可以参考本地草稿：

```text
drafts-local/format-demo.md
```

它在 `drafts-local/` 里，不会同步到 GitHub；需要预览时把它临时移回 `content/posts/`，看完再移走。

---

## 新建一个分类 / 标签

这个站点里，**文章分类主要用 `tags` 标签**，不需要在代码里注册。直接在文章的 front matter 里写：

```toml
tags = ['随笔', '技术']
```

保存后，新的标签会自动：

- 出现在首页右上角「文章版」下面
- 生成标签页 `/tags/标签名/`
- 出现在 `/tags/` 标签索引页

如果一篇文章写多个标签，它同时归入多个标签。

### 关于 categories

如果需要另一套分类，可以写：

```toml
categories = ['杂谈']
```

它会在文章页信息行显示，并生成 `/categories/` 页面；但首页右上角导航只显示 `tags`，不显示 `categories`。

### 注意事项

- 标签只能加在**已发布文章**上，草稿里的标签不会上线
- 标签名尽量用中文词语，不要带 `/`、`#` 等特殊字符
- 标签是按使用次数排的，文章多的排在前面
- 目前《区舍的装修记录》还没有标签，所以线上右上角暂时只显示「文章版」；给这篇文章加上 `tags = ['随笔']` 后，标签才会出现

---

## 本地预览

在项目目录执行：

```powershell
cd C:\Users\35034\sawa-blog
hugo server -D --renderToMemory
```

然后打开：

**http://localhost:1313/**

- `-D` 表示连草稿一起显示
- 保存文件后页面会自动刷新
- 停止预览：在终端按 `Ctrl+C`

只看正式构建结果：

```powershell
hugo --minify --cleanDestinationDir
```

结果生成在 `public/`。`public/` 已被 `.gitignore` 忽略，**不要手动提交它**，线上由 GitHub Actions 重新构建。

---

## 发布到 GitHub

确认：

1. 文章里 `draft = false`
2. 本地预览没有问题（`hugo` 构建没有报错）

然后在项目目录执行：

```powershell
cd C:\Users\35034\sawa-blog
git status
git add -A
git commit -m "post: 文章标题"
git push
```

推送后等待大约 30–60 秒，GitHub Actions 会自动重新构建并部署。线上地址：

**https://sawa-aaaa.github.io/**

如果浏览器还是旧内容，按 `Ctrl+F5` 强制刷新。

### 一键同步

不想每次手敲 Git 命令，可以直接双击仓库根目录的：

```text
sync.bat
```

它会：

1. 用 `hugo` 做一次正式构建检查（草稿不参与）
2. 执行 `git add -A`
3. 自动提交，默认提交信息为 `sync: 日期 时间`
4. 检测本机 `7897` 端口代理，有则经代理推送，没有则直接推送
5. 结束后暂停并显示结果

也可以从命令行运行并自定义提交说明：

```powershell
cd C:\Users\35034\sawa-blog
.\sync.ps1 -Message "post: 文章标题"
```

如果代理端口不是 `7897`：

```powershell
.\sync.ps1 -ProxyPort 7897
```

注意：脚本会同步当前仓库里所有未提交的改动，执行前可以先用 `git status` 看一下。`drafts-local/` 和 `public/` 已被忽略，不会被提交。

### 如果 push 连不上 GitHub

这台机器上 Git 不会自动使用 Windows 系统代理，需要手动指定 Clash 代理（当前端口是 `7897`）：

```powershell
git -c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897 push origin main
```

如果代理端口变了，去 Clash 设置里看实际端口再替换。也可以把代理写进当前仓库的本地配置：

```powershell
git config http.proxy http://127.0.0.1:7897
git config https.proxy http://127.0.0.1:7897
```

推送时如果弹出 GitHub 登录窗口，按提示登录即可。

### 不想每次 `cd`

可以用 `git -C` 指定仓库目录：

```powershell
git -C C:\Users\35034\sawa-blog add -A
git -C C:\Users\35034\sawa-blog commit -m "post: 文章标题"
git -C C:\Users\35034\sawa-blog -c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897 push origin main
```

### 常见问题

- **推送了但线上没更新**：打开仓库的 **Actions** 页面，查看 `Deploy Hugo site to Pages` 是否失败
- **文章没上线**：检查 `draft` 是否还是 `true`，或 front matter 格式是否写错
- **标签没显示**：标签只出现在已发布文章里，检查文章是否已发布、`tags` 是否拼写正确
- **构建报错**：看 Actions 日志里具体的文件和行号，常见原因是 front matter 引号或格式错误
- **提交时出现 `public/` 文件**：不应该出现，它已被 `.gitignore` 忽略，不要在项目外手动 `git add public`

---

## 修改站点外观与文字

配置文件是 `hugo.toml`：

- 顶层 `title`：浏览器标签、RSS 标题里的站名
- `description`：站点描述（SEO）
- `[params]`：作者、版块名等
- `[params.ui]`：页面上的可见文字

常用文案项：

```toml
[params]
  boardName = '文章版'    # 右上角的版块名

[params.ui]
  logo = 'SAWA'          # 左上角 logo 前半部分
  logoAccent = '的博客'   # 左上角红色部分
  tagline = ''           # logo 右边的小字，留空则不显示
  noticeTitle = '※文章版'
  noticeBody = ''
  footerQuote = '记录一些事情'
```

注意 `boardName` 在 `[params]` 下，不在 `[params.ui]` 里。

布局和样式在：

```text
layouts/            页面模板
assets/css/forum.css  视觉样式
```

一般只改文字就改 `hugo.toml`；改布局才需要动 `layouts/`。

---

## 发布流程一句话总结

```text
写 Markdown → draft = false → 本地 hugo server -D 预览 → git add / commit / push → Actions 自动部署
```
