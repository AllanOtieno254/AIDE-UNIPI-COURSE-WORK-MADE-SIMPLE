-module(l04).
-behavior(gen_server). %for exercise #5

-export([loclifo/0, lifo/0, lifo/1, push/2, pop/1, peek/1, loop_LIFO/1, test_LIFO/0, test_LIFO/1]).           %for exer. #1
-export([test_deleg/0, test_deleg/2, start_provider/0, provider_rpc/2]). %for exer. #2
-export([sleep/1, periodic_task/3, test_periodic/1]).       %for exer. #3

-export([start_avg/0]).
-export([gimme_avg/1, reset/0, peek_avg/0]).
-export([init/1, handle_call/3, handle_cast/2]).

% EXERCISE #1

%% Implement in Erlang a LIFO stack by means of a server process, along with
%% the relative operations push/2, pop/1, and peek/1.
%% Develop such functions (APIs) to hide the process-based nature of the data structure.
%% Devise first a possible solution to be used by processes within the same Erlang node.
%% Subsequently, propose it in a form to be possibly spawned on any connected Erlang node,
%% and used by remote processes as well.


%Note: as the different operations corresponds to exchanges of specific messages,

% a blocking-pop solution; intrinsically a concurrent data structure

%helper functions

cast(Dest, Msg) ->
  Dest ! {self(), Msg}.

rpc(Dest, Msg) ->
  Dest ! {self(), Msg},
  receive
    {Dest, Reply} -> Reply
  after 2000 ->
    io:format("No reply received in time for {~w, ~w} ! ~n",[Dest, Msg]),
    throw(noreply)
  end.

% API implementation

push(LIFO, Item) ->  %LIFO is the PID for the process that implements the stack
  cast(LIFO, {push, Item}).

pop(LIFO) ->
  rpc(LIFO, pop).

peek(LIFO) ->
  rpc(LIFO, peek).


% server loop

loop_LIFO(Stack) ->
  io:format("Current stack: ~w~n",[Stack]),
  receive
    {_From, {push, Item} } ->
      loop_LIFO([Item|Stack]);
    {From, pop} when Stack /= [] ->  %% CAUTION! Blocking pop!
      cast(From, hd(Stack)), %From ! {self(), hd(Stack)},
      loop_LIFO( tl(Stack) );
    {From, peek} when Stack /= [] ->
      cast(From, hd(Stack)), %From ! {self(), hd(Stack)},
      loop_LIFO( Stack );
    {From, peek} -> %case of empty stack
      cast(From, emptystack),
      loop_LIFO( Stack );
    _msg ->  %msg with invalid format is skipped
      io:format("Invalid message skipped: ~w~n",[_msg]),
      loop_LIFO( Stack )
  end.


% functions to create the data structure


loclifo() ->
  N = node(),
  L = spawn(N, fun()-> loop_LIFO([]) end ),
  io:format("Spawned process: ~w~n",[L]),
  L.

lifo() -> lifo( node() ).  %in this case, it is placed on localhost
lifo(Node) ->
  case Node == node() of
    false ->
      net_kernel:connect_node(Node),
      transfercode(Node);
    _ -> true
  end,
  io:format("Passed node: ~s~n",[Node]),
  L = spawn(Node, ?MODULE, loop_LIFO, [[]] ),
  io:format("Spawned process: ~w~n",[L]),
  L.

transfercode(Node) ->  %this may be necessary in case the module is not available on the remote node
  {l04, Binary, Filename} = code:get_object_code(l04),
  rpc:call(Node, code, load_binary, [l04, Filename, Binary]).


% A function to test our implementation

test_LIFO() ->
  test_LIFO( node() ).
test_LIFO(Node) ->
  MyLIFO = lifo(Node),
  io:format("MyLIFO created on node ~s with PID ~w~n",[Node,MyLIFO]),
  push(MyLIFO, 3),
  push(MyLIFO,5),
  pop(MyLIFO),
  io:format("Element at ToS: ~w~n",[peek(MyLIFO)]).


%% -----------------------------------------------------------------------

% EXERCISE #2

%% Write an Erlang server that delegates the execution of provided services
%% (requested by dedicated messages) to other different processes spawn by
%% the server at its start. E.g. the provided services could be the "add" and
%% "sub" operations, actually executed by the two "adder" and "subtracter"
%% processes, respectively.
%% Replies to clients must be handled by the delegates.


% test_deleg/0 executes a test on the system

% functions to test the delegation system

test_deleg() -> test_deleg(4,2).

test_deleg(X, Y) ->
  Provider = start_provider(),
  io:format("\nProvider created: ~w \n\n",[Provider]),
  Sum = provider_rpc(Provider, {add, X, Y}),
  io:format("\nResult received: Now I know that ~w + ~w = ~w\n\n", [X,Y,Sum]),
  Dif = provider_rpc(Provider, {sub, X, Y}),
  io:format("\nResult received: Now I know that ~w - ~w = ~w\n\n", [X,Y,Dif]),
  Stopped = provider_rpc(Provider, {stop}),
  if Stopped == ok -> io:format("\nSystem stopped\n\n");
    true -> io:format("\nProblem in stopping the system. \n\n")
  end.




%start the provider process returning its Pid

start_provider() ->
  spawn( fun() -> init_provider() end ).


provider_rpc(Provider, Message) ->
  Msg_id = make_ref(),  %a unique reference is created
  Provider ! {self(), Msg_id , Message},
  receive
    {Msg_id, Result} -> Result
  after 3000 ->
    noreply
  end.


%loop for the adder process

add_loop(Provider) ->
  receive
    {From, Msg_id, X, Y} ->
      io:format("    ~w -- result: ~w --> ~w~n",[Provider, X+Y, From]),
      From ! {Msg_id, X+Y},  % replies to the client "From", including the msg_id
      add_loop(Provider);
    {Provider, stop} ->
      ok;  %no more actions, stop
    _ -> add_loop(Provider)  %any other message is skipped
  end.

%loop for the subtractor process

sub_loop(Provider) ->
  receive
    {From, Msg_id, X, Y} ->
      io:format("    ~w -- result: ~w --> ~w~n",[Provider, X-Y, From]),
      From ! {Msg_id, X-Y},  % replies to the client "From", including the msg_id
      sub_loop(Provider);
    {Provider, stop} ->
      ok;  %no more actions, stop
    _ -> sub_loop(Provider)  %any other message is skipped
  end.


init_provider() ->
  Provider = self(),
  Adder = spawn( fun() -> add_loop(Provider) end ),
  Subtractor = spawn( fun() -> sub_loop(Provider) end ),
  provider_loop({Adder, Subtractor}).

%loop for the provider node

provider_loop(Delegates) ->
  receive
    {From, Msg_id, {add, X, Y} } ->
      element(1,Delegates) ! {From, Msg_id, X, Y},
      provider_loop(Delegates);
    {From, Msg_id, {sub, X, Y} } ->
      element(2,Delegates) ! {From, Msg_id, X, Y},
      provider_loop(Delegates);
    {From, Msg_id, {stop} } ->
      element(1, Delegates) ! {self(), stop},
      element(2, Delegates) ! {self(), stop},
      From ! {Msg_id, ok};
    _ ->
      provider_loop(Delegates)
  end.





% EXERCISE #3
%

sleep(Delay) ->
  receive
    after Delay -> ok
  end.

% in this solution, the "Mode" parameter determines if the tasks must be spaced by the provide value for Delay
% (using the atom "spaced") or if the tasks must occur every Delay milliseconds (any other value for Mode).

periodic_task_loop(Task, Delay, Mode) ->
  if Mode == spaced ->
    Task(),
    io:format("Task call completed~n", []);
    Mode /= spaced ->
      TId = spawn(Task),
      io:format("Task executed by process ~w ~n", [TId])
  end,
  sleep(Delay),
  receive   %in case a stop has been received, no further executions are triggered.
    stop -> ok
  after 0 ->
    periodic_task_loop(Task, Delay, Mode)
  end.

periodic_task(Task, Delay, Mode) ->
  Driver_ID = spawn( fun() -> periodic_task_loop(Task , Delay, Mode) end),
  io:format("PID of the Driver process: ~w ~n", [Driver_ID]),
  Driver_ID.


test_periodic(Mode) ->
  Driver_ID = periodic_task( fun()-> sleep(2000), io:format("Hello!\n") end , 500, Mode),
  sleep(4000),
  Driver_ID!stop.






% EXERCISE #4

%% Provide a solution in Erlang to the classical problem of "Bounded Buffer."
%% Test it from the shell.

% Exactly as Exercise 1, plus one guard on "push".
% In case a FIFO access policy would be preferrable, "command" functions have to be 
% redefined accordingly.
% Possibly, different semantics could be considered to avoid keeping messages on the mailbox.




% EXERCISE #5

%% Develop an implementation of the "Averaging server" (Lab 03 Exercise 2)
%% that exploits OTP gen_server.


% API functions

start_avg() ->
  gen_server:start({local, avg_server}, ?MODULE, [], []).

gimme_avg(X) ->
  gen_server:call(avg_server, {gimme, X}).

peek_avg() ->
  gen_server:call(avg_server, peek).

reset() ->
  gen_server:cast(avg_server, reset).


% gen_server CALLBACK FUNCTIONS

init(_Args) ->
  {ok,{0,0}}.   % general format: {ok, InitialState}

handle_call({gimme,N}, _From, {Total, Times}) ->
  NewTotal = Total+N,
  NewTimes = Times+1,
  {reply, NewTotal/NewTimes, {NewTotal, NewTimes}}; % general format: {reply, ReplyPayload, NewState}
handle_call(peek, _From, {Total, 0}) ->
  {reply, nan, {Total, 0}};     % general format: {reply, ReplyPayload, NewState}
handle_call(peek, _From, {Total, Times}) ->
  {reply, Total/Times, {Total, Times}}.     % general format: {reply, ReplyPayload, NewState}

handle_cast(reset, _State) ->
  {noreply, {0,0}}.           % general format: {noreply, NewState}
