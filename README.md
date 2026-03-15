# Erlang 进程 Demo

本 demo 展示 Erlang 中进程的创建和管理。

## 源代码

### process_demo.erl

```erlang
-module(process_demo).
-export([start/0, worker/1]).

start() ->
    % 创建多个工作进程
    Pids = [spawn(fun() -> worker(I) end) || I <- lists:seq(1, 3)],

    io:format("创建了 ~p 个进程: ~p~n", [length(Pids), Pids]),

    % 检查进程状态
    lists:foreach(fun(Pid) ->
        Status = is_process_alive(Pid),
        io:format("进程 ~p 存活: ~p~n", [Pid, Status])
    end, Pids),

    % 给每个进程发送停止消息
    lists:foreach(fun(Pid) -> Pid ! stop end, Pids),

    timer:sleep(500),
    io:format("主进程结束~n").

worker(Id) ->
    receive
        stop ->
            io:format("进程 ~p 收到停止信号~n", [Id]);
        {work, Data} ->
            Result = Data * 2,
            io:format("进程 ~p 处理数据: ~p * 2 = ~p~n", [Id, Data, Result]),
            worker(Id)
    end.
```

## 代码解释

- `spawn(fun() -> worker(I) end)` - 使用匿名函数创建新进程
- `is_process_alive(Pid)` - 检查进程是否仍在运行
- `lists:foreach/2` - 遍历列表对每个元素执行操作
- 进程使用递归实现持续运行，通过消息触发行为

## 运行方法

```bash
# 编译
erlc process_demo.erl

# 运行
erl -noshell -s process_demo start -s init stop
```

## 预期输出

```
创建了 3 个进程: [<0.80.0>,<0.81.0>,<0.82.0>]
进程 <0.80.0> 存活: true
进程 <0.81.0> 存活: true
进程 <0.82.0> 存活: true
进程 1 收到停止信号
进程 2 收到停止信号
进程 3 收到停止信号
主进程结束
```
