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
