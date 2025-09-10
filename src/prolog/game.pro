:- use_module(library(random)).

action_impact(none, 0).
action_impact(pressure, 1).
action_impact(work_to_rule, 2).
action_impact(wildcat, 3).
action_impact(all_out, 4).

init(State) :-
    random_between(11, 20, E),
    State = game_state{
        turn: 1,
        production: 100,
        profit_loss: 10,
        balance: E,
        prices: 100,
        wages: 100,
        support: 60,
        workers: 100,
        blacklegs: 0,
        game_seed: E,
        management: 100,
        offer: 0
    }.

update_blacklegs(State, all_out, NewState) :-
    NewBlacklegs is min(max(40 - State.support  // 2, 0), State.workers - random(1) - 1), 
    NewState = State.put(blacklegs, NewBlacklegs), !.

update_blacklegs(State, _Action, State).


update_support(State, Action, NewState) :-
    action_impact(Action, ActionImpact),
    NewSupport1 is State.support + ActionImpact + (State.wages - State.prices) * 200 / State.wages,

    (   (State.profit_loss < -20; State.balance < -60; State.wages > State.prices)
    ->  NewSupport2 is NewSupport1 - ActionImpact * 2
    ;   NewSupport2 = NewSupport1
    ),

    NewSupport is min(NewSupport2, 99),
    NewState1 = State.put(support, NewSupport),
    update_blacklegs(NewState1, Action, NewState).   

update_production(State, Action, NewState) :-
    action_impact(Action, ActionImpact),

    NewBalance is State.balance + State.profit_loss // 2,
    NewProduction is 4 * State.workers // 5 - (3 ** ActionImpact) * State.workers // 100 + State.game_seed + State.blacklegs * 2,
    NewProfitLoss is NewProduction - State.workers + 60 - 50 * State.wages // State.prices + random(2) + 1 - 3 * ActionImpact,

    NewState = State.put([
        balance = NewBalance, 
        production = NewProduction, 
        profit_loss = NewProfitLoss]).

compute_offer(State, Action, Offer) :-
    action_impact(Action, ActionImpact),

    (   Offer.balance > -90 -> B1 = 1 ; B1 = 0  ),
    (   ActionImpact < 2 -> A2 = 1 ; A2 = 0 ),
    Offer is State.offer + ActionImpact + B1 * (State.wages - State.price) + ((abs(State.)))

act(State, Action, NewState) :-
    update_support(State, Action, NewState1),
    update_production(NewState1, Action, NewState2),
    NewState = NewState2.




    
