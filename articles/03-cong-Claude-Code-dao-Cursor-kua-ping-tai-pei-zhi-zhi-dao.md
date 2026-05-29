# 从 Claude Code 到 Cursor：跨平台 AI 编程指南的配置之道

如果你同时使用 Claude Code 和 Cursor，你一定遇到过这个困扰：在 Claude Code 里设置好的行为指南，到了 Cursor 里就失效了。每次切换工具，AI 又回到了那个"默认假设、过度抽象、顺手乱改"的状态。你在一个工具上驯服了的 AI，到了另一个工具又变回了野马。

问题不在 AI 本身，而在于每个工具有自己读取行为指南的方式。Claude Code 读的是项目根目录的 `CLAUDE.md`，Cursor 读的是 `.cursor/rules/` 下的 `.mdc` 文件，而有些工具支持的是 Skill 系统。好消息是，你不需要为每个工具写一套不同的指南——你只需要理解它们的配置机制，然后用同一套内容去适配。

---

## Claude Code：CLAUDE.md 为核心

Claude Code 的配置路径最直接。项目根目录下的 `CLAUDE.md` 会被自动读取。你把 karpathy 四原则写在里面，每次对话开始时 AI 就会按这些原则行事。

Claude Code 还支持插件机制。通过插件市场安装 `karpathy-skills` 之后，这套指南在所有项目中全局生效，不需要每个项目都复制一份 CLAUDE.md。插件安装只需两条命令：

```
/plugin marketplace add forrestchang/andrej-karpathy-skills
/plugin install andrej-karpathy-skills@karpathy-skills
```

插件安装后，Claude Code 内部将指南挂载为 skill，每次对话自动启用。这是最省心的方式——一次安装，全局生效。

## Cursor：.cursor/rules/ 下的 .mdc 文件

Cursor 的配置机制不太一样。它读取的是项目 `.cursor/rules/` 目录下的 `.mdc` 文件。这个格式本质上和 CLAUDE.md 是一样的 markdown 内容，只是额外支持一个 `alwaysApply: true` 的前置声明。当这个标志设为 true 时，在 Cursor 中打开项目就会自动应用规则，不需要手动启用。

这个项目已经把 karpathy 四原则的 `.mdc` 文件预置在了仓库里。如果你在其他 Cursor 项目中使用，只需要把 `.cursor/rules/karpathy-guidelines.mdc` 复制过去即可。

Cursor 还支持个人级别的 Agent Skills 系统。将指南文件放入 `~/.cursor/skills/` 目录，就可以在个人所有项目中启用。这是一个类似 Claude Code 插件机制的全局方案。

## 统一的内容，不同的容器

三种工具（Claude Code 插件、Cursor .mdc 规则、Cursor SKILL.md）在格式上略有不同，但核心内容一模一样——都是那四条原则：编码前思考、简洁优先、精准修改、目标驱动执行。

这就是"写一次，多处运行"的模式。你维护一份核心内容，然后根据目标工具打包成不同格式。Claude Code 的全局方案走插件格式、项目级方案就是项目根目录的纯 Markdown；Cursor 的项目级方案走 `.mdc` 加 frontmatter、全局方案走 `~/.cursor/skills/` 下的 SKILL.md。你不需要维护多个版本的内容，只需要维护一个转换流程。

---

## 实操：维护一份源文件，自动产出多种格式

实际项目中，最实用的做法是：在你的项目根目录维护一份 `CLAUDE.md` 作为源文件，然后通过简单的手动复制，按需输出到对应位置：

复制到 `CLAUDE.md` → Claude Code 项目级生效。
复制到 `.cursor/rules/karpathy-guidelines.mdc` → Cursor 项目级生效。
复制到 `skills/karpathy-guidelines/SKILL.md` → 作为可复用的技能分发。

如果你管理多个项目，还可以把这份源文件放在你的 dotfiles 或内部模板仓库中，新项目初始化时自动复制过去。这样当指南内容更新时，你只需要修改一个文件，然后同步到所有项目中。

## 平台无关的指南才是好指南

CLAUDE.md、.mdc、SKILL.md 本质上是同一种东西的不同包装。它们都是给 AI 看的"项目简介+行为规范"。无论你用的是 Claude Code、Cursor，还是将来出现的其他 AI 编程工具，核心都是：**告诉 AI 你的代码标准是什么，以及遇到不确定的事情时该怎么做**。

这套四原则之所以能在多个平台间无缝迁移，就是因为它不依赖任何平台的特定功能——它只是四条用自然语言写成的纪律。平台会变，格式会变，但"先想清楚再动手、用最少的代码解决问题、只改该改的行、定义成功标准再执行"这四个原则不会变。

所以不用纠结该用哪种配置方式。选一个你用得最多的工具，把指南配好，然后其他工具保持同步就行。内容比格式重要，原则比工具持久。
