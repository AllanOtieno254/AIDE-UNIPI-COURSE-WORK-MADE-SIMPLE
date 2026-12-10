%% @doc This is the module to be developed in lab session 1 for the course
%% "Distributed Systems and Middleware Technologies."
%% @reference See the <a href="https://docenti.ing.unipi.it/a.bechini/distr/"> course webpage</a>.


-module(l01).

-export([hello/0, hello/1, hello/2, rsum/1, firstn/1, firstsq/1]).




%% Exercise #1

%% Write an Erlang module named "l01" with function hello/0 that prints
%% on the screen the sentence "Hello World!"using the function io:format/1.

%% @doc It prints out "Hello World!"
hello() ->
  io:format("Hello World!~n").



%% Exercise #2

%% In the developed module, insert another function hello/1 that takes a
%% string as argument and prints on the screen "Hello", followed by the
%% passed string. Use the function for formatted print io:format/2;
%% the placeholder for strings in the template string is "~s".
%% Test it from the shell.

hello(Name) ->
  io:format("Hello ~s~n", [Name]).



%% Exercise #3

%% Add another function hello/2 that behaves like the previous one, but prints
%% the sentence on the screen as many times as indicated by the last argument.

%simplistic version; what if we call,e.g., hello("Bob", -1). ???
hello(_, 0) ->
  ok;
hello(Name, Howmany) ->
  hello(Name),
  hello(Name, Howmany - 1).

%%%more robust version
%%hello(_, 0) ->
%%  ok;
%%hello(Name, Howmany) when is_number(Howmany), Howmany>0 ->
%%  hello(Name),
%%  hello(Name, Howmany - 1);
%%hello(_,_) -> iterationerror.




%% Exercise #4  trick: ACCUMULATOR

%% Write the function rsum/1 that, given a list of numbers, returns their sum,
%% computed recursively.
%% For the sake of performance, it must be implemented using tail recursion.

%% @doc For a list of numbers, it calculates their sum recursively.

%%%trivial version; problem: no tail recursion
%%rsum([]) ->0;
%%rsum([H|T]) -> H + rsum(T).


rsum(L) -> rsum(L, 0).

rsum([], Acc) -> Acc;
rsum([H | T], Acc) -> rsum(T, Acc + H).


%% Exercise #5  trick: accumulator list

%% Write the function firstn/1 that, given an integer number, returns a list containing
%% the sequences of integers for 1 up to the argument (included).

%% No tail recursion!
%%firstn_(0) -> [];
%%firstn_(N) -> firstn_(N-1)++[N].

firstn(N) -> firstn(N, []).
firstn(0, Result) -> Result;
firstn(N, Result) -> firstn(N-1, [N|Result]).

firstsq(N) -> [X*X||X <- firstn(N)].



