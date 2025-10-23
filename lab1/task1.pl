% Реализация стандартных предикатов

%length

length([], 0).
length([_|Y], N) :- length(Y, N1), N is N1 + 1.

%member

member(A, [A|_]).
member(A, [_|Z]) :- member(A, Z).
    

%append

append([], X, X).
append([A|X], Y, [A|Z]) :- append(X, Y, Z).

%remove

remove(X, [X|T], T).
remove(X, [Y|T], [Y|T1]) :- remove(X, T, T1).

%permute

permute([], []).
permute(L, [X|T]) :- remove(X, L, R), permute(R, T).
	
%sublist

sublist(S, L) :- append(_, L1, L), append(S, _, L1).

% Специальный предикат вариант 11 (Удаление элемента с заданным номером)

% Удаляем элемент на позиции N

% С использованием стандартных предикатов

std_remove_n(N, L, R) :-
    N > 0,                          
    length(B, N1),
    N1 is N - 1,
    append(B, [_|A], L),
    append(B, A, R).

% Без использования стандартных предикатов

remove_n(1, [_|T], T) :- !.
remove_n(N, [H|T], [H|R]) :-
    N > 1,
    N1 is N - 1,
    remove_n(N1, T, R).

% Предикат обработки числовых списков вариант 16 (Вычисление суммы двух векторов-списков (с учетом возможного несовпадения размерностей))

% С использованием стандартных предикатов

std_vector_sum([], [], []).

std_vector_sum([], V2, Result) :-
    append([], V2, Result).

std_vector_sum(V1, [], Result) :-
    append(V1, [], Result).

std_vector_sum([H1|T1], [H2|T2], Result) :-
    Sum is H1 + H2,
    std_vector_sum(T1, T2, RestResult),
    append([Sum], RestResult, Result).


% Без использования стандартных предикатов

vector_sum([], [], []).
vector_sum([], [H2|T2], [H2|TR]) :- vector_sum([], T2, TR).
vector_sum([H1|T1], [], [H1|TR]) :- vector_sum(T1, [], TR).
vector_sum([H1|T1], [H2|T2], [Sum|TR]) :-
    Sum is H1 + H2,
    vector_sum(T1, T2, TR).