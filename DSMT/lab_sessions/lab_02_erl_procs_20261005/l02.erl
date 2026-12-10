%% @doc This is the module to be developed in lab session 1 for the course
%% "Distributed Systems and Middleware Technologies."
%% @reference See the <a href="http://www.iet.unipi.it/a.bechini/distr/"> course webpage</a>.


-module(l02).

-export([take/2, reverse/1, reverse2/1, maxelem/1, maxelem2/1,
  splitter/1, splitter/2, splitterg/1, halve_them1/1, halve_them/1, halve_them2/1,
  halve_them3/1, deriv/1, deriv/2]).


%% Exercise #1

%% Write a function take/2 that, given an integer and a list, returns
%% the list element at the position indicated by the first parameter.
%% The corresponding library function is lists:nth/2


%% The first two clauses are intended to deal with anomalous uses.
take(_, []) -> indexError;
take(Index, _ ) when not is_integer(Index) -> indexError;
take(Index, _ ) when Index < 1 -> indexError;

take(1, [H | _]) -> H;
take(Index, [_ | T]) -> take(Index - 1, T).



%% Exercise #2

%% Implement the function reverse/1 that takes a list and returns it reversed:
%% e.g.reverse([1,2,3]) gives [3,2,1].
%% Note: the concatenation of two lists can be obtained by the operator "++".

reverse([]) -> [];
reverse([H | T]) -> reverse(T) ++ [H].
%problem: no tail recursion here.
%Let's find a more efficient solution.

reverse2(L) -> reverse2(L, []).

reverse2([], R) -> R;
reverse2([H|T], R) -> reverse2(T, [H|R]).



%% Exercise #3

%% Implement a function that returns the maximum element of a list of numbers
%% passed as argument.
%% Develop one version using "case" and another using "if".

maxelem([]) -> null;
maxelem([X]) -> X;
maxelem([H | T]) ->
  MT = maxelem(T),
  %%case H > MT of
  %%   true -> H;
  %%   false -> MT
  %% end.
  if H > MT -> H;
    true -> MT
  end.

%an implementation with guards (-> tail recursion)
maxelem2([]) -> null;
maxelem2([H|T]) -> maxelem2(T, H). %use an helper function with 2 params
maxelem2([], Res) -> Res;
maxelem2([H|T],Res) when H > Res -> maxelem2(T,H);
maxelem2([_|T],Res) -> maxelem2(T,Res).




%% Exercise #4  trick: ACCUMULATOR

%% Implement the function splitter/1 that takes a list of integers and
%% separates its elements in two lists, one with its even elements,
%% and the other with the odd elements.
%% It must return a tuple with both the calculated lists.

splitter(L) -> splitter(L, [], []).

splitter([], Odds, Evens) -> {lists:reverse(Odds), lists:reverse(Evens)};
splitter([H | T], Odds, Evens) ->
  Reminder = H rem 2,
  if Reminder =:= 0 -> splitter(T, Odds, [H | Evens]);
    true -> splitter(T, [H | Odds], Evens)
  end.

% Solution with guards:
splitterg(L) -> splitterg(L, [], []).
splitterg([], Odds, Evens) -> {lists:reverse(Odds), lists:reverse(Evens)};
splitterg([H | T], Odds, Evens) when H rem 2 =:= 0 ->
  splitter(T, Odds, [H | Evens]);
splitterg([H | T], Odds, Evens) -> splitter(T, [H | Odds], Evens).


splitter(Pred, L) -> splitter(Pred, L, [], []).
splitter(_, [], Ok, Ko) -> {lists:reverse(Ok), lists:reverse(Ko)};
splitter(Pred, [H | T], Ok, Ko) ->
  case Pred(H) of
    true -> splitter(Pred, T,[H | Ok], Ko);
    _ -> splitter(Pred, T, Ok, [H | Ko])
  end.



%% Exercise #5

%% Write a function that, given a list of numbers, returns a list with values
%% that correspond to half of values in the input list.
%% Develop a plain recursive solution, then a solution based on a
%% list comprehension.
%% Possibly, develop yet another one that makes use of lists:map/2.

halve_them1([]) -> [];
halve_them1([H | T]) -> [H / 2 | halve_them1(T)].






halve_them(L) -> halve_them(L, []).
halve_them([], R) -> lists:reverse(R);
halve_them([H|T], R) -> halve_them(T, [H/2|R]).







halve_them2(L) -> [E / 2 || E <- L].


halve_them3(L) -> lists:map(fun(N) -> N / 2 end, L).



%% Exercise #6

%% Write a function that, given a mathematical function R -> R, returns
%% a function that approximates its derivative.

deriv(F,H) -> fun(X) -> (F(X+H)-F(X))/H  end.

deriv(F) -> deriv(F, 0.0001). %%default value for epsilon: 0.0001

%%% example
%%Mycos = deriv(fun math:sin/1).
%%Mycos(math:pi()/2).