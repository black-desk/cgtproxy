<!--
SPDX-FileCopyrightText: 2025 Chen Linxuan <me@black-desk.cn>

SPDX-License-Identifier: MIT
-->

# 开发说明

[en](./development.md) | zh_CN

## 工作流程

cgtproxy的基本工作流程：

```text
文件系统通知器 [github.com/fsnotify/fsnotify]
|
| 新的inotify事件
v
cgroup监视器 [github.com/black-desk/cgtproxy/internal/cgfsmon]
|
| cgroup事件
v
路由管理器 [github.com/black-desk/cgtproxy/internal/routeman]
|
| 更新nft，使用nftman [github.com/black-desk/cgtproxy/internal/nftman]
v
内核中的netfilter框架
```

## 更新NFTables规则

与用C语言编写的`nft`用户空间工具不同，Google的golang
nftables实现不能像`nft -f ...`那样执行nft脚本，这使得我们必须找出`nft`向netlink套接字写入的底层表达式。

参考该golang包作者的一个[评论]，我们可以使用`nft --debug all -f ...`来检查`nft`中发生了什么。

[评论]: https://github.com/google/nftables/issues/5#issuecomment-451373151

我建议使用`nft --debug netlink -f ...`来检查写入netlink套接字的表达式，这有助于你找出应该使用`github.com/google/nftables/expr`中的哪个结构。

## 日志记录

`check config`默认启用日志，与主命令使用相同的`--log-file`和`LOG_LEVEL`设置。

- 使用`--log-file /path/to/cgtproxy.log`将JSON日志直接追加到文件，替代stderr和journald输出。新文件的权限为`0600`，父目录必须已存在。

- 当标准错误是终端时，日志写入标准错误；否则，日志会被发送到journald；

- 你可以使用环境变量`LOG_LEVEL`控制日志级别，可选值为：`debug`、`info`、`warn`、`error`、`dpanic`、`panic`、`fatal`；

## 测试

测试运行方法见[构建指南的测试章节](./build.zh_CN.md#测试)。

### CI覆盖率状态

CI会以普通构建和`debug`构建等多种模式运行测试，并分别上传覆盖率报告。Codecov会随着报告陆续到达而更新状态，在结果尚未收齐时可能暂时显示失败。应等所有测试任务完成、覆盖率报告处理完毕后，再判断Codecov的状态。

### 新增用例

本项目不做单元测试。

新增端到端测试用例时，在`test/e2e/cases/`下创建目录，提供完整的`config.yaml`和`test.sh`，[运行器](../test/e2e/run.sh)会自动发现该用例。每个用例的初始化入口见[run-case.sh](../test/e2e/run-case.sh)，公共网络搭建和`start_cgtproxy`、`probe`、`wait_until`等辅助函数见[common.sh](../test/e2e/common.sh)，测试客户端和普通回显服务端见[fixture](../test/e2e/fixture/)。用例无需导入内部包或模拟组件。

配置完全相同的用例可以将`config.yaml`设为相对符号链接，指向`test/e2e/configs/`中的共享文件。共享配置应视为只读；用例需要修改配置时，将变体写入`CASE_WORK`。

新增或修复路由行为时，使用真实流量验证预期结果，并为修复的问题添加回归场景。现有用例覆盖配置校验、本地cgroup路由与动态更新、网关转发、DNS劫持、协议和地址排除，以及退出时的规则清理。提交前运行普通构建和`debug`构建的测试；如有无法运行的检查，请在提交说明或PR中记录原因和已完成的验证。

## 发布

正式版和预发布版都由`Makefile`中的`PROJECT_VERSION`驱动。将版本修改（例如`0.3.4`或`0.3.4-rc.1`）提交到`master`后，`.github/workflows/cd.yaml`会自动完成release行为。
