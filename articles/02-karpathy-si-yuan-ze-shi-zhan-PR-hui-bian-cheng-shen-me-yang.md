# Karpathy 四原则实战：当 AI 不再过度抽象，PR 会变成什么样

想象一个场景：你让 AI "加一个导出用户数据的功能"，然后收到一个 PR diff——只涉及 3 个文件、15 行改动、没有引入任何新依赖、没有顺带重构相邻模块。再想象另一个场景：你告诉 AI "修复空 email 导致 validator 崩溃的 bug"，PR diff 里只有 3 行变化，精准命中问题行，没有"顺手"加 username 长度校验。

这并非理想化的乌托邦。这就是 Karpathy 四原则约束下的 AI 输出常态。

我们用 EXAMPLES.md 里的真实案例，看看四原则如何把一场 PR 灾难变成一次干净的手术。

## 编码前思考：从"默默执行"到"先问清楚"

**用户需求：** "给用户数据加导出功能"

**没有原则约束的 AI 输出（错误假设）：**

假设了导出全部用户（不考虑分页和隐私）、假设了导出到本地文件（没问是 API 还是下载）、假设了包含所有字段（没考虑敏感字段）、假设了 CSV 列名（没确认实际数据结构）。5 个假设，0 个确认。

**有原则约束的 AI 行为：**

停下来，列出假设，逐条确认：导出范围是所有用户还是筛选子集？格式是浏览器下载、后台作业还是 API 返回？包含哪些字段？数据量多大？

**PR 结果对比：** 无原则的 PR 可能直接包含一个 50+ 行的导出函数，有原则的 PR 在和人类确认后才开始写——而且确认后的实现路径往往比盲目开干简单得多（比如一个分页 JSON 的 API 端点就够了）。

## 简洁优先：从策略模式到一行函数

**用户需求：** "加一个计算折扣的函数"

**没有原则约束的 AI 输出（过度抽象）：**

```
DiscountStrategy (ABC)
├── PercentageDiscount
├── FixedDiscount
├── DiscountConfig (dataclass)
└── DiscountCalculator (主入口)
```

6 个类/抽象，30+ 行配置代码，只为算一个折扣。

**有原则约束的 AI 行为：**

```python
def calculate_discount(amount: float, percent: float) -> float:
    return amount * (percent / 100)
```

**PR 结果对比：** 无原则的 PR：+150 行，新增 3 个文件，引入 abc/enum/typing/dataclass 四个标准库。有原则的 PR：+3 行，零依赖。关键洞察：不是策略模式错了，而是现在不需要。当真正需要多种折扣类型时，再重构也来得及。

## 精准修改：从 drive-by refactoring 到手术刀

**用户需求：** "修复空 email 导致 validator 崩溃的 bug"

**没有原则约束的 AI 输出（附带伤害）：**

- "改进"了 email 校验逻辑（加了域名后缀检查）
- "顺手"加了 username 长度和字符校验
- 改了注释风格
- 加了 docstring
- 改了变量命名

一次 bug 修复，变成了 5 处无关改动。

**有原则约束的 AI 行为：**

```diff
- if not user_data.get('email'):
+ email = user_data.get('email', '')
+ if not email or not email.strip():
      raise ValueError("Email required")
- if '@' not in user_data['email']:
+ if '@' not in email:
      raise ValueError("Invalid email")
```

只改了三行，且每行都直接关联到被报告的 bug。

**PR 结果对比：** 无原则的 PR diff 难以 review——reviewer 需要分辨哪些是 bug 修复、哪些是 AI 的"自我发挥"。有原则的 PR 让 reviewer 可以放心 approve。这解释了为什么"drive-by refactoring"是开发者对 AI 代码不信任的首要原因——不是改错了，而是改得太多了。

## 目标驱动执行：从模糊承诺到可验证闭环

**用户需求：** "排序在分数相同时行为不稳定"

**没有原则约束的 AI 输出：**

立即修改排序逻辑，没有确认 bug、没有复现步骤。"修复"是否真的修复了问题？不得而知。

**有原则约束的 AI 行为：**

第一步：写一个能复现 bug 的测试。

```python
def test_sort_with_duplicate_scores():
    scores = [
        {'name': 'Alice', 'score': 100},
        {'name': 'Bob', 'score': 100},
        {'name': 'Charlie', 'score': 90},
    ]
    result = sort_scores(scores)
    assert result[0]['score'] == 100
    assert result[1]['score'] == 100
    assert result[2]['score'] == 90
```

第二步：确认测试失败（复现成功）。
第三步：修复排序逻辑。
第四步：确认测试通过。

**PR 结果对比：** 无原则的 PR 只有一个结论"已修复"。有原则的 PR 附带一个测试用例，证明 bug 确实存在、修复确实有效，且后续回归可被自动捕获。reviewer 看到的不是一个"修复"，而是一个完整的论证闭环。

## 四条原则合并看：一份干净的 PR 长什么样

没有原则约束的 AI，一份 PR 可能涉及 6 个以上文件、新增 150 到 500 行代码（其中大量是抽象层和猜测将来可能需要的功能），引入新的标准库依赖，reviewer 需要费力分辨哪些改动是必要的、哪些是 AI 的"即兴发挥"，而验证方式只是一句"我测过了"。有原则约束的 AI 交出来的 PR 则是另一幅景象：改动集中在 1 到 3 个文件，新增代码不超过 30 行，零新依赖，每一行改动都可以追溯到用户的具体请求，并且附带一个可复现的测试来证明修复有效。

Karpathy 四原则并没有教 AI 写出更高深的代码——它只是阻止了 AI 写出不该写的东西。而干净的 PR，本质上就是**只包含应该出现的改动，不包含其他任何东西**。

这也是为什么这个项目把最后一条原则叫做 "The test: Every changed line should trace directly to the user's request"。不是技术问题，是纪律问题。
