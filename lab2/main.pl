:- encoding(utf8).

% Предикат для поиска решения
solve(Chairman, Deputy, Secretary) :-
    % Генерация всех возможных кандидатов
    member(Chairman, [a, b, v, g, d, e]),
    member(Deputy, [a, b, v, g, d, e]),
    member(Secretary, [a, b, v, g, d, e]),
    
    % Все должности заняты разными людьми
    Chairman \= Deputy,
    Chairman \= Secretary,
    Deputy \= Secretary,
    
    % Проверка всех ограничений
    check_constraints(Chairman, Deputy, Secretary).

% Вспомогательный предикат для проверки вхождения в состав
in_board(Person, Chairman, Deputy, Secretary) :-
    member(Person, [Chairman, Deputy, Secretary]).

% Предикат для определения старшинства (true, если Person1 старше Person2)
is_senior(Person1, Person2, Chairman, Deputy, Secretary) :-
    Person1 = Chairman,
    member(Person2, [Deputy, Secretary]),
    !.
is_senior(Person1, Person2, Chairman, Deputy, Secretary) :-
    Person1 = Deputy,
    Person2 = Secretary.

% Проверка всех ограничений
check_constraints(Chairman, Deputy, Secretary) :-
    % 1. А не хочет входить, если Д не председатель
    constraint_1(Chairman, Deputy, Secretary),
    
    % 2. Б не хочет быть старшим над В
    constraint_2(Chairman, Deputy, Secretary),
    
    % 3. Б не хочет работать с Е
    constraint_3(Chairman, Deputy, Secretary),
    
    % 4. В не хочет работать, если Д и Е вместе в составе
    constraint_4(Chairman, Deputy, Secretary),
    
    % 5. В не будет работать, если Е председатель или Б секретарь
    constraint_5(Chairman, Deputy, Secretary),
    
    % 6. Г не будет работать с В или Д, если придётся им подчиняться
    constraint_6(Chairman, Deputy, Secretary),
    
    % 7. Д не хочет быть заместителем
    constraint_7(Chairman, Deputy, Secretary),
    
    % 8. Д не хочет быть секретарём, если в составе Г
    constraint_8(Chairman, Deputy, Secretary),
    
    % 9. Д не хочет работать с А, если Е не в составе
    constraint_9(Chairman, Deputy, Secretary),
    
    % 10. Е согласен работать только если председатель это он или В
    constraint_10(Chairman, Deputy, Secretary).

% Реализация ограничений

% 1. А не входит в состав ИЛИ Д это председатель
constraint_1(Chairman, Deputy, Secretary) :-
    \+ in_board(a, Chairman, Deputy, Secretary), !;
    Chairman = d.

% 2. Если Б и В в составе, Б не старше В
constraint_2(Chairman, Deputy, Secretary) :-
    \+ (in_board(b, Chairman, Deputy, Secretary),
        in_board(v, Chairman, Deputy, Secretary),
        is_senior(b, v, Chairman, Deputy, Secretary)).

% 3. Б и Е не могут быть вместе
constraint_3(Chairman, Deputy, Secretary) :-
    \+ (in_board(b, Chairman, Deputy, Secretary),
        in_board(e, Chairman, Deputy, Secretary)).

% 4. НЕ (В в составе И Д в составе И Е в составе)
constraint_4(Chairman, Deputy, Secretary) :-
    \+ (in_board(v, Chairman, Deputy, Secretary),
        in_board(d, Chairman, Deputy, Secretary),
        in_board(e, Chairman, Deputy, Secretary)).

% 5. В не в составе ИЛИ (Е не председатель И Б не секретарь)
constraint_5(Chairman, Deputy, Secretary) :-
    \+ in_board(v, Chairman, Deputy, Secretary), !;
    (Chairman \= e, Secretary \= b).

% 6. Г не подчиняется В или Д
constraint_6(Chairman, Deputy, Secretary) :-
    \+ (in_board(g, Chairman, Deputy, Secretary),
        (is_senior(v, g, Chairman, Deputy, Secretary);
         is_senior(d, g, Chairman, Deputy, Secretary))).

% 7. Д не заместитель
constraint_7(Chairman, Deputy, Secretary) :-
    Deputy \= d.

% 8. Д не секретарь ИЛИ Г не в составе
constraint_8(Chairman, Deputy, Secretary) :-
    Secretary \= d, !;
    \+ in_board(g, Chairman, Deputy, Secretary).

% 9. Д не в составе ИЛИ А не в составе ИЛИ Е в составе
constraint_9(Chairman, Deputy, Secretary) :-
    \+ in_board(d, Chairman, Deputy, Secretary), !;
    \+ in_board(a, Chairman, Deputy, Secretary), !;
    in_board(e, Chairman, Deputy, Secretary).

% 10. Е не в составе ИЛИ председатель это Е или В
constraint_10(Chairman, Deputy, Secretary) :-
    \+ in_board(e, Chairman, Deputy, Secretary), !;
    member(Chairman, [e, v]).

% Предикат для вывода решения
print_solution :-
    solve(Chairman, Deputy, Secretary),
    write('Решение найдено:'), nl,
    write('Председатель: '), write_person(Chairman), nl,
    write('Заместитель председателя: '), write_person(Deputy), nl,
    write('Секретарь: '), write_person(Secretary), nl,
    !.

% Вывод имени человека
write_person(a) :- write('А').
write_person(b) :- write('Б').
write_person(v) :- write('В').
write_person(g) :- write('Г').
write_person(d) :- write('Д').
write_person(e) :- write('Е').

% Предикат для проверки единственности решения
count_solutions(Count) :-
    findall([Chairman, Deputy, Secretary], 
            solve(Chairman, Deputy, Secretary), 
            Solutions),
    length(Solutions, Count).

% Предикат для анализа решения
analyze :-
    write('=== Анализ решения логической задачи ==='), nl, nl,
    count_solutions(Count),
    write('Количество найденных решений: '), write(Count), nl, nl,
    (Count = 1 -> 
        write('Решение непротиворечиво (найдено ровно одно решение)'), nl, nl,
        print_solution
    ;
        write('ОШИБКА: Найдено более одного решения или решений нет'), nl
    ).