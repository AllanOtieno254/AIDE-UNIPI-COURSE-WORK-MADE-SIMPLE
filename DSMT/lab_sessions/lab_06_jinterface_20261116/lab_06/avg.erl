-module(avg).

-export([start_avgserver/1, gimme_avg/2, test_avgserver/0]).



% EXERCISE #2

%% Write a server that receives one number per request, and at each request
%% prints out the average of all the numbers received so far and replies
%% back with such a result.
%% Write a "client" function to test the server.


% The helper function start_avgserver(Server_name) returns a tuple with the server name and PID.
% Format for the message to the server: {self(), MsgID, Mynumber} - MsgID must be a ref (unique).
% "Client" function to request service to the server: gimme_avg/1
% test_avgserver() is a simple test for the system.

avgserver_loop(Total, Times) ->  % both Total and Times at start = 0
  receive
    {From,MsgID,Num} ->
      NewTotal = Total + Num,   NewTimes = Times +1,
      Avg = NewTotal/NewTimes,
      io:format("    SERVER - got ~p - Current avg: ~p~n", [Num,Avg]),
      From ! {MsgID,Avg},        % reply to the client
      avgserver_loop(NewTotal, NewTimes);
    stop ->                       % a stop message received
      io:format("    SERVER - stop message received~n"),
      ok_server_stopped;
    _msg ->                       % any other msg must be read and ignored
      io:format("    SERVER: received message ~p~n", [_msg]),
      avgserver_loop(Total, Times)
  end.

start_avgserver(Server_name) ->
  Serv_pid = spawn(fun() -> avgserver_loop(0,0) end ),
  register(Server_name, Serv_pid),   % process registration
  {Server_name, Serv_pid}.           % info about name and PID is returned in one tuple


gimme_avg(Server, NextNum) ->
  MsgID = make_ref(),                % unique ref to be used as message ID
  Server ! {self(), MsgID, NextNum},
  receive
    {MsgID, Avg} ->
      io:format("CLIENT - current avg received: ~p~n", [Avg])
  after
    5000 ->
      io:format("CLIENT - No reply from server.~n")
  end.

test_avgserver() ->
  {Server_name, Server_PID} = start_avgserver(pipposerver),
  io:format("Server: ~p ~p~n", [Server_name, Server_PID]),
  gimme_avg(pipposerver, 10),
  gimme_avg(pipposerver, 8),
  pipposerver!ciao,
%%  exit(whereis(pipposerver),kill),
  pipposerver!stop,
  gimme_avg(Server_PID, 3).


