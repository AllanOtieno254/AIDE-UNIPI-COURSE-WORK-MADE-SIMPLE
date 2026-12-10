-module(l03).

-export([flatten/1, flatten2/1, flatten3/1, flatten4/1,
  start_avgserver/1, gimme_avg/2, test_avgserver/0,
  start_ring/1, test_ring/0, test_ring/2,
  start_star/1, test_star/0, test_star/2]).


% EXERCISE #1

%% Implement the function flatten(L) that flattens the argument list L.
%% A flattened list has no list as an element. Flattening L means
%% producing a list from L by substituting each list in it with the
%% corresponding elements deriving from its flattening.
%% E.g.: [1,[2,3,[4,5]], 6,[7]] ---> [1,2,3,4,5,6,7]


% a solution using list concatenation; not efficient
% no tail recursion
flatten([]) -> [];
flatten([H|T]) ->           %this matches any non-empty list
  flatten(H) ++ flatten(T);
flatten(E) -> [E].          %this matches E only if it is not a list


% a solution with an "accumulator" arg, which is populated from the back; no guards, only pattern matching
% no tail recursion

flatten2(L) -> flatten2(L, []).

flatten2([], Result) -> Result;
flatten2([H|T], Result) ->          %this matches any non-empty list
  flatten2(H, flatten2(T, Result));
flatten2(E, Result) -> [E|Result].  %this matches E only if it is not a list


% a solution with an"accumulator" arg, using a guard w/ BIF is_list.
% It's "partially" tail-recursive.

flatten3(L) -> lists:reverse(flatten3(L, [])).

flatten3([], Result) -> Result;
flatten3([H | T], Result) when not is_list(H) ->
  flatten3(T, [H | Result]);         % tail recursion
flatten3([H | T], Result) ->         % in this case, H must be flattened
  flatten3(T, flatten3(H, Result)).  % no tail recursion


% a full tail-recursive solution, using as additional args a temporary stack and
% the result accumulator
% the Stack arg is intended to host the elements that still need to be flatten

flatten4(L) ->
  lists:reverse( flatten4(L, [], []) ).

% args in flatten4/3: flatten(Curr, Stack, Result)
% Curr: current list under flattening - Stack:  to host lists to be flattened
% Result: to accumulate the already flattened elements (in reverse order)
flatten4([], [], Result) -> Result;     % the Result is ready
flatten4([], [Hstk | Tstk], Result) ->  % pop from Stack the next list to flatten
  flatten4(Hstk, Tstk, Result);
flatten4([H | T], Stack, Result) when not is_list(H) -> % H is a simple element, so we can move it to Result
  flatten4(T, Stack, [H | Result]);
flatten4([H | T], Stack, Result) -> % H is a list, so it must be flattened, and T is pushed back to the Stack
  flatten4(H, [T | Stack], Result).


%test example: l02:flatten([ 3, [9,2], [ 0, [8], [5, [6, 7]] ], [], [4], 1] ).


%% -----------------------------------------------------------------------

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


%% -----------------------------------------------------------------------

% EXERCISE #3

%% Write an Erlang process able to setup and use a RING of N processes
%% (the process is part of the ring); let's refer to it as the "coordinator".
%% Each process in the ring (except the coordinator) must be able to receive
%% a message ("token") and forward it to the next node. The coordinator
%% receives commands on what to do by means of specific incoming messages.
%% In particular, the coordinator can be asked to perform R rounds of tokens
%% on the ring.
%% Test the system by first setting up a ring of 5 processes, and then ask
%% the coordinator to perform 3 rounds of "token passing" on the ring.



%start a ring with N nodes, returning the Pid of the coordinator node
start_ring(N) ->
  Coordinator = spawn( fun() -> coord_loop() end ),
  Coordinator ! {setupring, N},
  Coordinator.


%loop for any node in the ring except the coordinator

link_loop(NextProc) ->  %NextProc is the PID of the process to send the token to
  receive
    {From, TokenMsg} ->
      io:format("    ~w -- ~p --> ~w ~n",[From, TokenMsg, self()]),
      NextProc ! {self(), TokenMsg},
      link_loop(NextProc);
    stop ->
      NextProc ! stop,  %no more actions, stop is propagated
      node_stopped;
    _ -> link_loop(NextProc)  %any other message is skipped
  end.


%loop for the coordinator node
coord_loop() -> coord_loop(nonext).
coord_loop(NextProc) ->  %%Next is the Pid of the next node in the ring (or 'nonext' at spawning)
  receive
    {setupring, N}  when not is_pid(NextProc) ->
      coord_loop( create_ring(N) );  % the ring is created, and the returned PID refers to the next process
    {rounds, N} when is_pid(NextProc) ->
      run_rounds(NextProc, N),
      coord_loop(NextProc);
    stopall ->
      NextProc ! stop,
      coord_loop(NextProc);
    stop ->
      coordinator_stopped;
    _ ->
      coord_loop(NextProc)
  end.


%funct to create the line of processes that composes the ring. Executed by the Coordinator

create_ring(N) ->
  create_ring(self(), N-1). %returns the Pid of the process the coordinator must send messages to

create_ring(Pid, 0) -> Pid;
create_ring(Destination_Pid, N) ->
  Curr_Pid = spawn(fun() -> link_loop(Destination_Pid) end),
  io:format("  The Coordinator created the node ~p~n",[Curr_Pid]),
  create_ring(Curr_Pid, N-1).


%funct to run N rounds of token messages along the ring, passing the message "token"

run_rounds(NextProc, N) -> run_rounds(NextProc, 0, N).
run_rounds(_, X, X) ->  % last iteration
  io:format("  === NO MORE ROUNDS ===\n\n"),
  rounds_over;
run_rounds(NextProc, Count, N) ->
  NextProc ! {self(), token},
  receive
    {From, token} ->
      io:format("    ~w -- token --> ~w (coordinator)~n",[From, self()]),
      io:format("  Round ~w completed~n",[Count+1]),
      run_rounds(NextProc, Count+1, N)
  end.



% helper functions to test the ring system: test_ring/0 for the test requested in the text
test_ring() -> test_ring(5,3).
test_ring(NNodes, NRounds) ->  %% NNodes: # of nodes in the ring; NRounds: # or ring rounds to do
  Coordinator = start_ring(NNodes),
  io:format("\n~w-nodes ring creation issued to Coordinator ~w \n\n",[NNodes, Coordinator]),
  Coordinator ! {rounds, NRounds},
  io:format("\nRounds ~w command issued\n\n", [NRounds]),
%%  Coordinator ! stopall,
  io:format("\nstopall command issued\n\n").



%% -----------------------------------------------------------------------

% EXERCISE #4

%% Write an Erlang process - the "coordinator" - able to spawn N processes
%% and to communicate with each of them (thus, according to a STAR topology).
%% Any process at a star end must be able to echo back to the coordinator
%% one specially-structured message ("baton").
%% The coordinator receives commands on what to do by means of dedicated
%% incoming messages. In particular, the coordinator can be asked to perform
%% B bounces of batons on the star: a bounce corresponds to sending a baton
%% to all the "end" processes, and getting all the replies back from them.
%%Possibly, add the ability to terminate the processes at the star ends
%% (w/o being killed!).


%start an N-tip star, returning a list with the Pids of the end processes
start_star(N) ->
  Coordinator = spawn( fun() -> star_coord_loop() end ),
  Coordinator ! {setupstar, N},
  Coordinator.


%loop for an "end process"
end_loop(Coord) ->
  receive
    {Coord, baton} -> %only messages from coord match this pattern
      io:format("    ~w -- baton --> ~w -- baton --> ~w~n",[Coord, self(), Coord]),
      Coord ! {self(), baton},  % bounces the baton back to the coordinator
      end_loop(Coord);
    stop ->
      ok;  %no more actions, stop
    _othermsg -> end_loop(Coord)  %any other message is skipped
  end.


%loop for the coordinator node
star_coord_loop() -> star_coord_loop(noends).
star_coord_loop(EndsList) ->  %%Next is the Pid of the next node in the ring (or 'nonext' at spawning)
  receive
    {setupstar, N}  when not is_list(EndsList) ->
      star_coord_loop( create_star(N) );
    {setupstar, N} ->  %what case is this?
      stopends(EndsList),
      star_coord_loop( create_star(N) );
    {bounce, N} ->
      run_bounces(EndsList, N),
      star_coord_loop(EndsList);
    stop ->
      stopends(EndsList);  %% stop all the end processes, then ordinarily stops
    _othermsg ->  %% skip messages with invalid pattern
      star_coord_loop(EndsList)
  end.


%funct to create the N end-processes of the star. Executed by the Coordinator

create_star(N) ->
  create_star([], self(), N). %returns the Pid of the process the coordinator must sent messages to

create_star(Pid_list, _Coord, 0) -> Pid_list;
create_star(Pid_list, Coord, N) ->
  End = spawn(fun() -> end_loop( Coord ) end ),
  io:format("  The Star Center created the end node ~p~n",[End]),
  create_star([End | Pid_list], Coord, N-1).

%%% A more compact solution with list comprehension
%%create_star(N) ->
%%  Coord = self(),
%%  [spawn(fun() -> end_loop( Coord ) end ) || _ <- lists:seq(1,N)]. %lists:seq/2 gives a seq of int

%funct to send a stop message to all the processes in the list "EndsList"
%simple solution, via a list comprehension
stopends(EndsList) ->  %passed: list of end processes
  [End ! stop || End <- EndsList].


%funct to run N bounces with all the end-processes
run_bounces(EndsList, NBounces) -> run_bounces(EndsList, 0, NBounces).
run_bounces(_, Count, NBounces) when Count == NBounces ->
  io:format("  === NO MORE BOUNCES ===\n\n"),
  bounces_over;
run_bounces(EndsList, Count, NBounces) ->
  sendall(EndsList),
  receiveall(EndsList),
  io:format("  Bounce nr. ~w completed~n",[Count+1]),
  run_bounces(EndsList, Count+1, NBounces).


%a simple way to send the message to all the destinations in the argument: with a list comprehension
sendall(Destinations) ->
  [End ! {self(), baton} || End <- Destinations].
%%%another way:
%%sendall(Destinations) ->
%%  lists:foreach(fun(Dest) Dest ! {self(), baton} end, Destinations),
%%  ok.

%function to receive one message from each process in "EndsList"
receiveall([]) -> ok;
receiveall(EndsList) ->
  receive
    {From,baton} ->
      case lists:member(From, EndsList) of
        true -> receiveall( lists:delete(From,EndsList) );  % "delete" removes "From" from "EndsList"
        _ -> receiveall(EndsList)  %skip messages from invalid senders
      end;
    _othermsg -> receiveall(EndsList)  %skip not well-formatted messages
  end.



% functions to test the ring system; test_ring/0 for the test requested in the text
test_star() -> test_star(4,2).
test_star(NEnds, NBounces) ->  %% NEnds: # of star points; NRounds: # or ring rounds to do
  Coordinator = start_star(NEnds),
  io:format("\n~w-point star creation issued to Coordinator ~w \n\n",[NEnds, Coordinator]),
  Coordinator ! {bounce, NBounces},
  io:format("\nBounce ~w command issued\n\n", [NBounces]),
  Coordinator ! stop,
  io:format("\nStop command issued\n\n").
