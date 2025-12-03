:- encoding(utf8).



get_val(Key, [Key-Value|_], Value) :- !.
get_val(Key, [_|Tail], Value) :- get_val(Key, Tail, Value).

is_sorted([]).
is_sorted([_]).
is_sorted([Type1, Type2 | Tail]) :-
    Type1 \= Type2,
    is_sorted([Type2 | Tail]).

is_goal_state([ [], Right, [], _, _ ]) :-
    is_sorted(Right).

% Операция 1: Слева -> тупик
apply_op1( [ [H|T], Right, Siding, Count, Ops ], 
           [ T,     Right, [H|Siding], NewCount, [op1|Ops] ]) :-
    NewCount is Count + 1.

% Операция 2: Тупик-> Справа
apply_op2( [ Left, Right, [H|S], Count, Ops ], 
           [ Left, [H|Right], S, NewCount, [op2|Ops] ]) :-
    NewCount is Count + 1.

% операция 3: Слева -> Справа
apply_op3( [ [H|T], Right, Siding, Count, Ops ], 
           [ T,     [H|Right], Siding, NewCount, [op3|Ops] ]) :-
    NewCount is Count + 1.

apply_operation(State, OpName, NewState) :-
    (   apply_op1(State, NewState), OpName = op1
    ;   apply_op2(State, NewState), OpName = op2
    ;   apply_op3(State, NewState), OpName = op3
    ).

% DFS

dfs_search(InitialState, _, Solution, Stats) :-
    get_time(StartTime),
    
    InitialState = [L, _, _, _, _],
    length(L, TotalCars),
    MaxDepth is (TotalCars * 3) // 2,
    
    nb_setval(dfs_nodes, 0),
    
    (dfs_recursive(InitialState, MaxDepth, [], FinalState) ->
        Result = success
    ;   Result = fail
    ),
    
    get_time(EndTime),
    TimeMs is (EndTime - StartTime) * 1000,
    nb_getval(dfs_nodes, NodesExpanded),
    
    (Result = success ->
        FinalState = [_, _, _, OpCount, RevOps],
        reverse(RevOps, Solution),
        IsComplete = true,
        SolDepth = OpCount
    ;
        Solution = [],
        IsComplete = false,
        SolDepth = 0,
        OpCount = 0
    ),
    
    Stats = [
        strategy-dfs,
        time_ms-TimeMs,
        nodes-NodesExpanded,
        depth-SolDepth,
        ops-OpCount,
        complete-IsComplete
    ].

dfs_recursive(State, _, _, State) :-
    is_goal_state(State).


dfs_recursive(State, Limit, Visited, FinalState) :-
    State = [_, _, _, Depth, _],
    Depth < Limit,
    
    nb_getval(dfs_nodes, N), N1 is N + 1, nb_setval(dfs_nodes, N1),
    
    apply_operation(State, _, NextState),
    \+ member(NextState, Visited),
    dfs_recursive(NextState, Limit, [State|Visited], FinalState).

% BFS

bfs_search(InitialState, _, Solution, Stats) :-
    get_time(StartTime),
    Queue = [InitialState],
    Visited = [], 
    nb_setval(bfs_nodes, 0),
    
    (bfs_process(Queue, [InitialState], FinalState) ->
        Result = success
    ;   Result = fail
    ),
    
    get_time(EndTime),
    TimeMs is (EndTime - StartTime) * 1000,
    nb_getval(bfs_nodes, NodesExpanded),
    
    (Result = success ->
        FinalState = [_, _, _, OpCount, RevOps],
        reverse(RevOps, Solution),
        IsComplete = true
    ;
        Solution = [],
        IsComplete = false,
        OpCount = 0
    ),
    
    Stats = [
        strategy-bfs,
        time_ms-TimeMs,
        nodes-NodesExpanded,
        depth-OpCount,
        ops-OpCount,
        complete-IsComplete
    ].

bfs_process([HeadState|_], _, HeadState) :-
    is_goal_state(HeadState).



bfs_process([CurrentState|RestQueue], Visited, FinalState) :-
    nb_getval(bfs_nodes, N), N1 is N + 1, nb_setval(bfs_nodes, N1),
    
    findall(NextState, (
        apply_operation(CurrentState, _, NextState),
        \+ member(NextState, Visited),
        \+ member(NextState, RestQueue)
    ), NewStates),
    
    append(RestQueue, NewStates, NewQueue),
    append(Visited, NewStates, NewVisited),
    bfs_process(NewQueue, NewVisited, FinalState).

% IDFS

idfs_search(InitialState, _, Solution, Stats) :-
    get_time(StartTime),
    
    InitialState = [L, _, _, _, _],
    length(L, TotalCars),
    MaxLimit is (TotalCars * 3) // 2,
    
    nb_setval(idfs_nodes, 0),
    
    (idfs_iteration(InitialState, 1, MaxLimit, FinalState, _) ->
        Result = success
    ;   Result = fail
    ),
    
    get_time(EndTime),
    TimeMs is (EndTime - StartTime) * 1000,
    nb_getval(idfs_nodes, NodesExpanded),
    
    (Result = success ->
        FinalState = [_, _, _, OpCount, RevOps],
        reverse(RevOps, Solution),
        IsComplete = true
    ;
        Solution = [],
        IsComplete = false,
        OpCount = 0
    ),
    
    Stats = [
        strategy-idfs,
        time_ms-TimeMs,
        nodes-NodesExpanded,
        depth-OpCount,
        ops-OpCount,
        complete-IsComplete
    ].

idfs_iteration(State, Limit, _, FinalState, Limit) :-
    idfs_bounded(State, Limit, [], FinalState).

idfs_iteration(State, Limit, MaxLimit, FinalState, TotalIter) :-
    Limit < MaxLimit,
    NextLimit is Limit + 1,
    idfs_iteration(State, NextLimit, MaxLimit, FinalState, TotalIter).

idfs_bounded(State, _, _, State) :-
    is_goal_state(State).

idfs_bounded(State, Limit, Visited, FinalState) :-
    State = [_, _, _, Depth, _],
    Depth < Limit,
    
    nb_getval(idfs_nodes, N), N1 is N + 1, nb_setval(idfs_nodes, N1),
    
    apply_operation(State, _, NextState),
    \+ member(NextState, Visited),
    idfs_bounded(NextState, Limit, [State|Visited], FinalState).

% Анализ безопасности

security_analysis(Solution, InitialState, _, Report) :-
    InitialState = [LStart, _, _, _, _],
    count_cars(LStart, B_Start, W_Start),
    
    (check_sequence(InitialState, Solution, FinalState, Errors) ->
        Status = ok
    ;   Status = error, FinalState = failed
    ),
    
    (FinalState \= failed ->
        FinalState = [LFinal, RFinal, SFinal, _, _],
        count_cars(LFinal, BL, WL),
        count_cars(RFinal, BR, WR),
        count_cars(SFinal, BS, WS),
        B_End is BL + BR + BS,
        W_End is WL + WR + WS,
        
        (B_Start == B_End, W_Start == W_End -> ValidCount = true ; ValidCount = false),
        (is_sorted(RFinal) -> ValidSort = true ; ValidSort = false),
        (LFinal == [], SFinal == [] -> ValidEmpty = true ; ValidEmpty = false)
    ;
        ValidCount = false, ValidSort = false, ValidEmpty = false
    ),
    
    (Status == ok, ValidCount, ValidSort, ValidEmpty -> Valid = true ; Valid = false),
    
    Report = [
        status-Status,
        errors-Errors,
        valid-Valid
    ].

check_sequence(State, [], State, []).
check_sequence(State, [Op|Tail], FinalState, Errors) :-
    (apply_operation(State, Op, NextState) ->
        check_sequence(NextState, Tail, FinalState, Errors)
    ;
        Errors = ['Invalid op', Op],
        fail
    ).

count_cars(List, B, W) :-
    include(==(b), List, Bs), length(Bs, B),
    include(==(w), List, Ws), length(Ws, W).

% Сравнение


compare_strategies(InitialState, N, Report) :-
    dfs_search(InitialState, _, SolDFS, DfsStats),
    bfs_search(InitialState, _, SolBFS, BfsStats),
    idfs_search(InitialState, _, SolIDFS, IdfsStats),
    
    get_val(time_ms, DfsStats, TimeD),
    get_val(time_ms, BfsStats, TimeB),
    get_val(time_ms, IdfsStats, TimeI),
    

    
    min_list([TimeD, TimeB, TimeI], MinTime),
    (MinTime == TimeD -> Fastest = dfs; MinTime == TimeB -> Fastest = bfs; Fastest = idfs),
    
    get_val(nodes, DfsStats, NodesD),
    get_val(nodes, BfsStats, NodesB),
    get_val(nodes, IdfsStats, NodesI),
    

    min_list([NodesD, NodesB, NodesI], MinNodes),
    (MinNodes == NodesD -> Efficient = dfs; MinNodes == NodesB -> Efficient = bfs; Efficient = idfs),
    
    Report = [
        n-N,
        dfs_sol-SolDFS,
        bfs_sol-SolBFS,
        idfs_sol-SolIDFS,
        dfs_stats-DfsStats,
        bfs_stats-BfsStats,
        idfs_stats-IdfsStats,
        fastest-Fastest,
        efficient-Efficient
    ].

print_solution(Solution, Stats, StrategyName) :-
    get_val(complete, Stats, Comp),
    get_val(ops, Stats, Ops),
    get_val(nodes, Stats, Nodes),
    get_val(time_ms, Stats, Time),

    format('~n========================================~n'),
    format('СТРАТЕГИЯ: ~w~n', [StrategyName]),
    format('========================================~n'),
    format('Найдено решение: ~w~n', [Comp]),
    format('Количество операций: ~w~n', [Ops]),
    format('Развернуто узлов: ~w~n', [Nodes]),
    format('Время выполнения: ~2f мс~n', [Time]),
    format('========================================~n'),
    format('ПУТЬ РЕШЕНИЯ:~n~w~n', [Solution]),
    format('========================================~n').

print_comparison(Report) :-
    get_val(n, Report, N),
    get_val(dfs_stats, Report, DS),
    get_val(bfs_stats, Report, BS),
    get_val(idfs_stats, Report, IS),
    get_val(fastest, Report, Fast),
    get_val(efficient, Report, Eff),

    get_val(time_ms, DS, T1), get_val(nodes, DS, N1), get_val(ops, DS, O1),
    get_val(time_ms, BS, T2), get_val(nodes, BS, N2), get_val(ops, BS, O2),
    get_val(time_ms, IS, T3), get_val(nodes, IS, N3), get_val(ops, IS, O3),

    format('~n>>> ИТОГОВЫЙ ОТЧЕТ ДЛЯ N=~w <<<~n', [N]),
    format('| Стратегия | Время (мс) | Узлы | Длина |~n'),
    format('|-----------|------------|------|-------|~n'),
    format('| DFS       | ~2f    | ~w | ~w    |~n', [T1, N1, O1]),
    format('| BFS       | ~2f    | ~w | ~w    |~n', [T2, N2, O2]),
    format('| IDFS      | ~2f    | ~w | ~w    |~n', [T3, N3, O3]),
    format('Лучшая по времени: ~w~n', [Fast]),
    format('Лучшая по памяти (узлам): ~w~n', [Eff]).

% функция main и тест кейсы


run_test_case(State, N) :-
    compare_strategies(State, N, Report),
    
    get_val(dfs_sol, Report, SolD), get_val(dfs_stats, Report, StatD),
    get_val(bfs_sol, Report, SolB), get_val(bfs_stats, Report, StatB),
    get_val(idfs_sol, Report, SolI), get_val(idfs_stats, Report, StatI),

    print_solution(SolD, StatD, 'DFS'),
    print_solution(SolB, StatB, 'BFS'),
    print_solution(SolI, StatI, 'IDFS'),
    
    security_analysis(SolB, State, _, SecReport),
    get_val(valid, SecReport, IsValid),
    format('АНАЛИЗ БЕЗОПАСНОСТИ (BFS): Валидность = ~w~n', [IsValid]),
    
    print_comparison(Report).

main :-
    format('~n--- ЗАПУСК ТЕСТА N=2 ---~n'),
    L1 = [b, w, b, w],
    State1 = [L1, [], [], 0, []],
    run_test_case(State1, 2),
    
    format('~n--- ЗАПУСК ТЕСТА N=3 ---~n'),
    L2 = [b, b, w, w, b, w],
    State2 = [L2, [], [], 0, []],
    run_test_case(State2, 3),
    
    format('~n--- ЗАПУСК ТЕСТА N=4 ---~n'),
    L3 = [w, b, w, b, w, b, w, b],
    State3 = [L3, [], [], 0, []],
    run_test_case(State3, 4).
