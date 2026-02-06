:- [codigo_comum].

%------------------------------------------------------------------------------------------------------------
%
%                                                Projeto LP
%                                               Joao Fidalgo
%                                                AL103471
%                                                2021/2022
%
% 2.1--------------------------------------------------------------------------------------------------------
% O predicado extrai_ilhas_linha, tem como argumentos N_L (numero de uma linha), Linha (lista corrspondente
% uma linha do puzzle) e Ilhas (lista ordenada que contem as ilhas da respetiva linha). O predicado extrai
% recursivamente todas os elementos da Linha, que tenham P > 0, ou seja, numero de pontes maior que 0. Como
% a estrutura das ilhas e "ilha(P, Linha, Coluna)", falta ainda determinar em cada recursao a Linha e a
% Coluna (Posicao) de cada ilha. Para tal recorre-se ao valor de N_L, que sera o valor da linha de
% qualquer ilha da Linha. Para obter o valor da Coluna subtrai-se ao indice total da linha, o indice parial
% (indice total da linha que esta a ser recursivamente alterada). 



extrai_ilhas_linha(N_L, Linha, Ilhas):-
    extrai_ilhas_linha(N_L, Linha, Linha , Ilhas).

extrai_ilhas_linha(_, [], _,[]).                                        /*Caso de paragem, quando a             
                                                                        Linha for vazia, a recursao para*/

extrai_ilhas_linha(N_L, [P|R], LO, [ilha(P, (N_L, Ind))| R_Ilhas]):-
    P > 0,
    length(R, Parcial),
    length(LO, Total),
    Ind is Total - Parcial,
    extrai_ilhas_linha(N_L, R, LO, R_Ilhas).


extrai_ilhas_linha(N_L, [P|R], LO, Ilhas):-                     /*Caso em que a Pos avaliada nao e uma ilha*/
    P =< 0,
    extrai_ilhas_linha(N_L, R, LO, Ilhas).



% 2.2--------------------------------------------------------------------------------------------------------
% O predicado ilhas, recebe como argumentos Puz (lista ordenada em forma de matriz, cada elemento e uma
% linha) e Ilhas (lista ordenada que contem todas as ilhas do puzzle). Dado o Puzzle, Puz, as ilhas que 
% correspondem ao mesmo sao dadas, pelo uso recursivo do predicado extrai_ilhas_linha em cada linha, e
% atraves do meta-predicado append, a adicao das ilhas de cada linha ao todo, Ilhas.


ilhas(Puz, Ilhas):-
    ilhas(Puz, Ilhas, 0).                                                    

ilhas([], [], _).                                            /*Caso de paragem, quando o Puz for vazio, as
                                                ilhas a adicionar a Ilhas serao 0, terminando a recursao.*/

ilhas([P|R], Ilhas, N_linha):-
    Prox_linha is N_linha + 1,
    extrai_ilhas_linha(Prox_linha, P, L_Ilhas1),
    ilhas(R, L_Ilhas2, Prox_linha),
    append(L_Ilhas1, L_Ilhas2, Ilhas).


% 2.3%------------------------------------------Auxiliar-----------------------------------------------------
% O predicado aux_linhas recebe como argumentos, Ilhas (lista ordenada de todas as ilhas do puzzle), Ilha 
% (estrutura da ilha que esta a ser avaliada) e Poss_VL (lista ordenada das possiveis vizinhas da linha da
% Ilha). Para tal, vai se iterar recursivamente sobre, a lista Ilhas, a procura de ilhas que correspondam
% a mesma linha da Ilha, e que nao sejam ela propria. Atraves do meta-predicado, append, sempre que em
% alguma iteracao o predicado se depare com uma possivel vizinha de Ilha, junta as outras ja descobertas.

aux_linhas(Ilhas, Ilha, Poss_VL):-
    aux_linhas(Ilhas, Ilha, Poss_VL, []).

aux_linhas([],_, Aux, Aux).                                  /*Caso de paragem, quando nao houver mais ilhas
                                                            para iterar sobre, Poss_VL e igual a Aux, lista 
                                                            que guarda as possiveis vizinhas da Ilha.*/

aux_linhas([ilha(P1, (L1, C1))|R], ilha(P, (L, C)), Poss_VL, Aux):-
    L = L1, C \= C1 ->
    append(Aux, [ilha(P1, (L1, C1))], Next_Aux),
    aux_linhas(R, ilha(P, (L, C)), Poss_VL, Next_Aux);
    aux_linhas(R, ilha(P, (L, C)), Poss_VL, Aux).

                                                            /*Caso a condicao de a linha (L1) corresponder
                                                    a linha da Ilha (L), e as colunas serem diferentes seja
                                                    verdadeira, o predicado adiciona a ilha a Aux, caso seja
                                                    falso, passa logo para a proxima ilha de Ilhas.*/



% O predicado aux_colunas, recebe como argumentos os mesmo que aux_linhas, diferindo apenas no terceiro
% argumento, que neste predicado, sera Poss_VC (lista ordenada com as possiveis vizinhas da Ilha da mesma
% coluna). Desta vez a condicao sera a coluna ser igual a da Ilha, e as linhas diferentes.


aux_colunas(Ilhas, Ilha, Poss_VC):-
    aux_colunas(Ilhas, Ilha, Poss_VC, []).

aux_colunas([],_, Aux, Aux).

aux_colunas([ilha(P1, (L1, C1))|R], ilha(P, (L, C)), Poss_VC, Aux):-
    C = C1, L \= L1 ->
    append(Aux, [ilha(P1, (L1, C1))], Next_Aux),
    aux_colunas(R, ilha(P, (L, C)), Poss_VC, Next_Aux);
    aux_colunas(R, ilha(P, (L, C)), Poss_VC, Aux).
                                                            /*Caso a condicao de a coluna (C1) corresponder
                                                    a coluna da Ilha (C), e as linhas serem diferentes seja
                                                    verdadeira, o predicado adiciona a ilha a Aux, caso seja
                                                    falso, passa logo para a proxima ilha de Ilhas.*/


%------------------------------------------------Auxiliar----------------------------------------------------
% O predicado esquerda_e_direita tem como argumentos Poss_VL (Lista de possiveis ilhas vizinhas da mesma
% linha), N_C (numero da coluna da Ilha cujas vizinhas se pretende achar), Poss_VEsq (Parte de Poss_VL, com
% apenas as ilhas da esquerda), Poss_VDir (Parte de Poss_VL, com apenas as ilhas da direita). Dando Poss_VL,
% e N_C, conclui-se que PossEsq, serao todas as ilhas cuja coluna e menor que N_C, sendo estas adicionadas
% recursivamente, a Aux1 atraves do meta-predicado append. Caso a condicao Cl < N_C nao se verifique,
% cinclui-se que a ilha avaliada e uma possivel vizinha da direita, sendo adicionada do mesmo modo que as da
% esquerda, so que a Aux2.

esquerda_e_direita(Poss_VL, N_C, Poss_VEsq, Poss_VDir):-
        esquerda_e_direita(Poss_VL, N_C, Poss_VEsq, Poss_VDir, [], []).

esquerda_e_direita([], _, Aux1, Aux2, Aux1, Aux2).

esquerda_e_direita([ilha(Pl, (Ll, Cl))|Rl], N_C, Esquerda, Direita, Aux1, Aux2):-
    Cl < N_C ->
    append(Aux1, [ilha(Pl, (Ll, Cl))], Next_Aux1),
    esquerda_e_direita(Rl, N_C, Esquerda, Direita, Next_Aux1, Aux2);
    append(Aux2, [ilha(Pl, (Ll, Cl))], Next_Aux2),
    esquerda_e_direita(Rl, N_C, Esquerda, Direita, Aux1, Next_Aux2).


% O predicado cima_e_baixo tem como argumentos Poss_VC (Lista de possiveis ilhas vizinhas da mesma coluna),
% N_L (numero da linha da Ilha cujas vizinhas se pretende achar), Poss_VCima (Parte de Poss_VC, com apenas as
% ilhas de cima), Poss_VBaixo (Parte de Poss_VL, com apenas as ilhas de baixo). Os processos envolvidos neste
% predicado sao os mesmos que no predicado esquerda_e_direita, mudando as devidas variaveis, e avaliando as
% linhas das ilhas de Poss_VC, em vez das colunas.


cima_e_baixo(Poss_VC, N_L, Poss_VCima, Poss_VBaixo):-
    cima_e_baixo(Poss_VC, N_L, Poss_VCima, Poss_VBaixo, [], []).

cima_e_baixo([], _, Aux1, Aux2, Aux1, Aux2).

cima_e_baixo([ilha(Pc, (Lc, Cc))|Rc], N_L, Cima, Baixo, Aux1, Aux2):-
    Lc < N_L ->
    append(Aux1, [ilha(Pc, (Lc, Cc))], Next_Aux1),
    cima_e_baixo(Rc, N_L, Cima, Baixo, Next_Aux1, Aux2);
    append(Aux2, [ilha(Pc, (Lc, Cc))], Next_Aux2),
    cima_e_baixo(Rc, N_L, Cima, Baixo, Aux1, Next_Aux2).


%------------------------------------------------Auxiliar----------------------------------------------------
% O predicado ultimo tem como argumento uma lista e o ultimo elemento dessa mesma lista. Caso a lista tennha
% length (comprimento) 1, o ultimo elemento dessa lista e o unico elemento presente na mesma. Caso contrario
% itera-se sobre a mesma lista, mas sem o primeiro elemento.

ultimo([P|R], U):- length([P|R], N), N > 1, ultimo(R, U).
ultimo(L, U):- length(L, N), N =< 1, L = U.


% o predico primeiro, faz o mesmo que o ultimo, apenas inverte a lista dada no argumento, antes de iterar
% sobre a mesma.

primeiro(L, P):- reverse(L, LR), ultimo(LR, P).


%-----------------------------------------------Funcao Geral-------------------------------------------------
% O predicado vizinhas, e o predicado que junta todas as auxiliares previamente definidas, com o intuito de
% dar a lista das vizinhas de uma certa Ilha. Como tal tem como argumentos uma lista que contem todas as
% ilhas dos puzzle, a estrutura com toda a informacao referente a ilha cujas vizinhas se pretende ter, e 
% Vizinhas que e a lista de todas as vizinhas da ultima. Dados os primeiros argumentos, e possivel achar
% as possiveis vizinhas de cima, esquerda, direita e baixo em listas separadas, atraves dos predicados
% auxiliares ja definidos. Por fim, como as vizinhas sao as ilhas mais proximas da ilha do segundo argunento
% caso seja da esquerda/cima, sera a ilha das possiveis que tem o maior valor na coluna/linha, respetivamente.
% Para as vizinhas da/de direita/baixo, sera a ilha das possiveis com menos valor na coluna/linha. Atendendo
% a ordem das vizinhas na lista Vizinhas (cima, esquerda, direita, baixo), junta-se todas estas atraves de
% append.


vizinhas([ilha(P1, (L1, C1))|R], ilha(P, (L, C)), Vizinhas):-
    aux_linhas([ilha(P1, (L1, C1))|R], ilha(P, (L, C)), Poss_VL),
    aux_colunas([ilha(P1, (L1, C1))|R], ilha(P, (L, C)), Poss_VC),
    esquerda_e_direita(Poss_VL, C, Esq, Dir),
    cima_e_baixo(Poss_VC, L, Cima, Baixo),
    ultimo(Cima, Vizinha1),
    ultimo(Esq, Vizinha2),
    primeiro(Dir, Vizinha3),
    primeiro(Baixo, Vizinha4),
    append([Vizinha1,Vizinha2,Vizinha3,Vizinha4], Vizinhas).

% 2.4--------------------------------------------------------------------------------------------------------
% O predicado inf_ilha, tem como argumentos Ilhas (lista de todas as ilhas do puzzle), Ilha (estrutura com as
% informacoes de uma ilha) e lista com outras informacoes a cerca da ilha do segundo argumento. O terceiro
% argumento tem como elementos, em concreto, Ilha, V (vizinhas de Ilha), e uma lista vazia, que futuramente,
% sera, ou nao, preenchida com posicoes correspondentes a pontes.

inf_ilha(Ilhas, Ilha, [Ilha,V|[[]]]):-
    vizinhas(Ilhas, Ilha, V).

% O predicado estao tem como argumentos Ilhas (lista de todas as ilhas do puzzle), e Estado (lista com toda a
% informacao de cada Ilha). Para tal itera-se sobre a lista Ilhas, com o predicado auxiliar, inf_ilha,
% juntando sempre cada lista dada por cada iteracao desse predicado auxiliar as listas ja descobertas.

estado(Ilhas, Estado):-
    estado(Ilhas, Ilhas, Estado, []).

estado([], _, Aux, Aux).

estado([P|R], Ilhas, Estado, Aux):-
    inf_ilha(Ilhas, P, Inf),
    append(Aux, [Inf], N_Aux),
    estado(R, Ilhas, Estado, N_Aux).

% 2.5--------------------------------------------------------------------------------------------------------
% O predicado posicoes_entre tem como argumentos, duas posicoes de estrutura (Linha, Coluna), e Posicoes 
% (lista das posicoes entre os dois primeiros argumentos). Explicando o raciocinio por detras das posicoes
% entre duas posicoes da mesma linha, cuja a primeira esta antes da segunda, facilmente se percebe os outros
% tres casos (Pos1 depois de Pos2 horizontalmente, Pos1 antes e depois de Pos 2 verticalmente). O predicado,
% tem que verificar entao de que caso se trata, e tal como referi, tomaremos como exemplo duas posicoes 
% horizontais cuja a primeira vem antes da segunda. Para tal, atraves do meta-predicado findall, between e
% member se acha, primeiro, a lista com todos os valores das colunas, das posicoes entre as duas posicoes
% dadas como argumentos (L_Colunas). So a seguir e que se cria a lista Posicoes onde, neste caso, o valor da
% linha de todas as posicoes do meio e igual, sendo os valores das colunas das respetivas posicoes os
% elementos de L_Colunas. O raciocinioe o mesmo para os outros casos alterando apenas a ordem com que se
% acha as corrdenadas dos extremos do meio, e, no caso das verticais, se comparar valores de linhas, em vez,
% de colunas.

posicoes_entre((L1,C1),(L2, C2), Posicoes):-
    L1 =:= L2,
    C1 =< C2,
    Prim_C is C1 + 1,
    Ult_C is C2 - 1,
    findall(X, between(Prim_C,Ult_C,X), L_Colunas),
    findall((L1, Pos), member(Pos, L_Colunas), Posicoes).

posicoes_entre((L1,C1),(L2, C2), Posicoes):-
    C1 =:= C2,
    L1 =< L2,
    Prim_L is L1 + 1,
    Ult_L is L2 - 1,
    findall(X, between(Prim_L,Ult_L,X), L_Linhas),
    findall((Pos, C1), member(Pos, L_Linhas), Posicoes).

    posicoes_entre((L1,C1),(L2, C2), Posicoes):-
    L1 =:= L2,
    C1 > C2,
    Prim_C is C2 + 1,
    Ult_C is C1 - 1,
    findall(X, between(Prim_C,Ult_C,X), L_Colunas),
    findall((L1, Pos), member(Pos, L_Colunas), Posicoes).

posicoes_entre((L1,C1),(L2, C2), Posicoes):-
    C1 =:= C2,
    L1 > L2,
    Prim_L is L2 + 1,
    Ult_L is L1 - 1,
    findall(X, between(Prim_L,Ult_L,X), L_Linhas),
    findall((Pos, C1), member(Pos, L_Linhas), Posicoes).


% 2.6--------------------------------------------------------------------------------------------------------
% O predicado cria_ponte tem como argumentos duas posicoes com a estutura (Linha, Coluna), e um terceiro 
% argumento, a estrutura de uma ponte. 

cria_ponte((L1, C1), (L2, C2), ponte((L1, C1), (L2, C2))):-
    L1 < L2, C1 = C2;
    C1 < C2, L1 = L2.

cria_ponte((L1, C1), (L2, C2), ponte((L2, C2), (L1, C1))):-
    L1 > L2, C1 = C2;
    C1 > C2, L1 = L2.



% 2.7--------------------------------------------------------------------------------------------------------
% O predicado caminho_livre tem como argumentos duas posicoes com a estrutura (Coluna, Linha), Posicoes (a
% lista cujos elementos sao posicoes entre as posicoes dos 2 primeiros argumentos) e duas estruturas com a 
% informacao de duas ilhas, vizinhas uma da outra, fazendo um total de 5 argumentos. 
caminho_livre(Pos1, Pos2, _, ilha(_, Pos1), ilha(_, Pos2)).

caminho_livre(Pos1, Pos2, _, ilha(_, Pos2), ilha(_, Pos1)).

caminho_livre(Pos1, Pos2, Posicoes, ilha(_, (L1, C1)), ilha(_, (L2, C1))):-
    posicoes_entre(Pos1, Pos2, Posicoes),
    posicoes_entre((L1,C1), (L2,C1), Pos_entre),
    findall((L, C), (member((L, C), Posicoes), member((L, C), Pos_entre)), Intersecao),
    length(Intersecao, 0).

caminho_livre(Pos1, Pos2, Posicoes, ilha(_, (L1, C1)), ilha(_, (L1, C2))):-
    posicoes_entre(Pos1, Pos2, Posicoes),
    posicoes_entre((L1,C1), (L1,C2), Pos_entre),
    findall((L, C), (member((L, C), Posicoes), member((L, C), Pos_entre)), Intersecao),
    length(Intersecao, 0).



% 2.8--------------------------------------------------------------------------------------------------------
% O predicado actualiza_vizinhas_entrada tem como argumentos duas posicoes entre as quais sera adicionada uma
% ponte, Pos1 e Pos2, Posicoes (a lista cujos elementos sao posicoes entre as posicoes dos 2 primeiros
% argumentos, onde sera posta a ponte), uma entrada (lista com toda a informacao referente a ilha dessa mesma
% entrada) e a nova entrada (lista com a informacao atualizada referente a ilha da entrada do quarto
% argumento). A informacao atualiza, sera a lista das vizinhas, pois certas ilhas podem deixar de ser 
% vizinhas com  a ocupacao de certas posicoes, ao ser colocada a ponte entre Pos1 e Pos2.

actualiza_vizinhas_entrada(Pos1, Pos2, Posicoes, [Ilha, Vizinhas, Pontes], [Ilha, N_Vizinhas, Pontes]):-
    findall(ilha(P, (L, C)), (member(ilha(P, (L, C)), Vizinhas), caminho_livre(Pos1, Pos2, Posicoes,
     Ilha, ilha(P, (L, C)))), N_Vizinhas ).


% 2.9--------------------------------------------------------------------------------------------------------
% O predicado actualiza_vizinhas_apos_pontes te como argumentos uma lista, que representa o estado do puzzle
% (contem todas as entradas de cada ilha), duas posicoes, Pos1 e Pos2, entre as quais de foi adicionada uma
% ponte, e Novo_estado, que e a lista com o estado do puzzle depois da colocacao da ponte, podendo nao haver,
% alteracoes caso a ponte posta, nao se cruze entre outras duas ilhas vizinhas.

actualiza_vizinhas_apos_pontes([P|R], Pos1, Pos2, Novo_estado):-
    actualiza_vizinhas_apos_pontes([P|R], Pos1, Pos2, Novo_estado, []).

actualiza_vizinhas_apos_pontes([], _, _, Aux, Aux).


actualiza_vizinhas_apos_pontes([P|R], Pos1, Pos2, Novo_estado, Aux):-
    posicoes_entre(Pos1, Pos2, Posicoes),
    actualiza_vizinhas_entrada(Pos1, Pos2, Posicoes, P, Nova_entrada),
    append(Aux, [Nova_entrada], N_Aux),
    actualiza_vizinhas_apos_pontes(R, Pos1, Pos2, Novo_estado, N_Aux).



% 2.10------------------------------------------------------------------------------------------------------%
% O predicado ilhas_terminadas tem como argumentos uma lista que representa o estado do puzzle (lista com
% todas as entradas referentes a cada ilha do puzzle), e uma lista cujos elementos sao ilhas terminadas, isto
% e, ilhas cujo numero de pontes e igual ao length (tamanho) da lista de Pontes da respetiva entrada.

ilhas_terminadas([], []).

ilhas_terminadas([[ilha(P, (L, C)), _, Pontes]|R], [ilha(P, (L, C))|Aux]):-
    integer(P),
    length(Pontes, P),!,
    ilhas_terminadas(R, Aux).

ilhas_terminadas([_|R],  Ilhas_term):-
    ilhas_terminadas(R, Ilhas_term).

%-----------------------------------------------------------------------------------------------------------%
% intersecao e o predicado que tem como argumento duas listas e a intersecao das mesmas, ou seja, o elementos
% comuns as duas numa so lista.

intersecao(_,[],[]):- !.

intersecao(L1,[P|L2],I):-
    \+ member(P,L1),!,
    intersecao(L1,L2,I).

intersecao(L1,[P|L2],[P|I]):-
    intersecao(L1,L2,I).


% 2.11------------------------------------------------------------------------------------------------------%
% O predicado tira_ilhas_terminadas tem como argumentos uma lista cujos elementos sao ilhas terminadas, outra
% lista que contem as informacoes demuma ilha (entrada), e uma nova entrada que sera a mesma que o segundo 
% argumento, podendo diferir, na lista das vizinhas, pois caso uma ilha esteja na lista das ilhas terminadas
% e nas vizinhas de uma entrada, tera que ser removida das vizinhas da mesma, resultando numa nova entrada.

tira_ilhas_terminadas_entrada(Ilhas_term, [Ilha, Vizinhas, Pontes], [Ilha, N_Vizinhas, Pontes]):-
    intersecao(Ilhas_term, Vizinhas, L),
    findall(X, (member(X, Vizinhas), \+ member(X,L)),N_Vizinhas).



% 2.12------------------------------------------------------------------------------------------------------%
% O predicado tira_ilhas_terminadas tem como argumentos uma lista que representa o estado do puzzle, outra 
% lista com as ilhas terminadas, e Novo_estado, que resultara da atualizacao das vizinhas de cada entrada
% do primeiro argumento. Para tal, basta apenas, iterar recursivamente sobre cada entrada lista do estado,
% com o predicado tira_ilhas_terminadas.

tira_ilhas_terminadas([P|R], Ilhas_term, Novo_estado):-
    tira_ilhas_terminadas([P|R], Ilhas_term, Novo_estado, []).

tira_ilhas_terminadas([], _, Aux, Aux).

tira_ilhas_terminadas([P|R], Ilhas_term, Novo_estado, Aux):-
    tira_ilhas_terminadas_entrada(Ilhas_term, P, N_P),
    append(Aux , [N_P], N_Aux),
    tira_ilhas_terminadas(R, Ilhas_term, Novo_estado, N_Aux).


% 2.13------------------------------------------------------------------------------------------------------%
% O predicado marca_ilhas_terminadas_entrada tem como argumentos uma lista cujos elementos sao as ilhas
% terminadas, uma entrada, e uma nova entrada, que resulta na mudanca do numero de pontes da entrada do 
% segundo argumento, por 'X', caso a ilha do ultimo pertenca a lista das ilhas terminadas. 

marca_ilhas_terminadas_entrada([],[ilha(P, (L, C)), Vizinhas, Pontes], [ilha(P, (L, C)), Vizinhas, Pontes]).

marca_ilhas_terminadas_entrada([Prim|R], [ilha(P, (L, C)), Vizinhas, Pontes], [ilha(N_P, (L, C)), Vizinhas, Pontes]):-
    ilha(P, (L, C)) = Prim ->
    N_P = 'X';
    marca_ilhas_terminadas_entrada(R, [ilha(P, (L, C)), Vizinhas, Pontes], [ilha(N_P, (L, C)), Vizinhas, Pontes]).

% 2.14------------------------------------------------------------------------------------------------------%
% O predicado marca_ilhas_terminadas tem como argumentos, uma lista que representa o estado do puzzle, uma
% lista cujos elementos sao as ilhas terminadas e o novo estado, que resulta da iteracao do predicado
% marca_ilhas_terminadas_entrada sobre cada entrada, ou seja, cada elemento do primeiro argumento. 


marca_ilhas_terminadas([P|R], Ilhas_term, Novo_estado):-
    marca_ilhas_terminadas([P|R], Ilhas_term, Novo_estado, []).

marca_ilhas_terminadas([], _, Aux, Aux).

marca_ilhas_terminadas([P|R], Ilhas_term, Novo_estado, Aux):-
    marca_ilhas_terminadas_entrada(Ilhas_term, P, N_P),
    append(Aux , [N_P], N_Aux),
    marca_ilhas_terminadas(R, Ilhas_term, Novo_estado, N_Aux).


% 2.15------------------------------------------------------------------------------------------------------%
% O predicado trata_ilhas_terminadas tem como argumentos Estado (lista com as entradas do puzzle) e
% Novo_estado (lista como as entradas di puzzle depois de interadas pelos predicados ilhas_terminadas e
% marca_ilhas_terminadas).

trata_ilhas_terminadas(Estado, Novo_estado):-
    ilhas_terminadas(Estado, Ilhas_term),
    marca_ilhas_terminadas(Estado, Ilhas_term, Novo_estado1),
    tira_ilhas_terminadas(Novo_estado1, Ilhas_term, Novo_estado).



% 2.16------------------------------------------------------------------------------------------------------%
% O predicado junta_pontes_aux tem como argumentos N_P (numero de pontes a colocar),  duas ilhas, Ilha1 e
% Ilha2, entras as quais se vai colocar uma ponte, e duas entradas correspondentes as entradas de Estado elementos
% Novo_estado1, variaveis que faram parte de um maplist que necessita deste predicado auxiliar para adicionar
% as respetivas pontes a cada entrada do Estado. So havera mudanca nas entradas cujas ilhas estao numa das
% pontas da ponte(s), adicionadas. Para se criar a nova lista com a(s) nova(s) ponte(s), recorre se ao meta-
% -predicado maplist, que ira gerar uma lista de elementos iguais dependendo, o comprimento do valor de N_P.

junta_pontes_aux(N_P, Ilha1, Ilha2, [IlhaE, Vizinhas, _], [IlhaE, Vizinhas, Pontes]):-
    Ponte_Ilhas = [Ilha1, Ilha2],
    member(IlhaE, Ponte_Ilhas),
    Ilha1 = ilha(_, Pos1),
    Ilha2 = ilha(_, Pos2),
    cria_ponte(Pos1, Pos2, Ponte),
    length(Pontes, N_P),
    maplist(=(Ponte), Pontes).

junta_pontes_aux(_ , Ilha1, Ilha2, [IlhaE|R], [IlhaE|R]):-
    Ponte_Ilhas = [Ilha1, Ilha2],
    \+ member(IlhaE, Ponte_Ilhas).

% O predicado junta_pontes tem como argumentos Estado (lista de entradas dos puzzle), N_P (numero de pontes
% a adicionar), duas ilhas, que ficarao unidas por uma ou mais pontes, e o Novo_estado, que resulta da
% conjugacao do predicado auxiliar junta_pontes_aux e do meta-predicado maplist (alterando apenas a lista
% das pontes de cada entrada, se necessario). Com a atualizacao, de seguida, da lista das vizinhas de cada
% entrada, pois apos a adicao das pontes podera haver adicao de ilhas, as ilhas terminadas, tendo assim,
% antes, que atualizar a lista das ilhas terminadas, atraves do predicado trata_ilhas_terminadas.

junta_pontes(Estado, N_P, Ilha1, Ilha2, Novo_estado):-
    Ilha1 = ilha(_, Pos1),
    Ilha2 = ilha(_, Pos2),
    maplist(junta_pontes_aux(N_P, Ilha1, Ilha2), Estado, Novo_estado1),
    trata_ilhas_terminadas(Novo_estado1, I_term),
    actualiza_vizinhas_apos_pontes(I_term, Pos1, Pos2, Novo_estado).







