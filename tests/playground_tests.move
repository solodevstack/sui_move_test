
#[test_only]
module playground::playground_tests;
use std::debug;
use sui::test_scenario;
use playground::playground::{Self, BookShop, AdminCapability,Book, get_book_price, get_shop_balance};
use sui::balance::{Self, Balance};
use sui::coin::{Self,Coin};
use sui::sui::SUI;
use sui::test_scenario::next_tx;
use sui::coin::mint_for_testing;

const ENotImplemented: u64 = 0;

#[test]
fun test_playground() {
   let shop_address = @0xA;

    let buyer = @0xB;

    let mut scenario_val = test_scenario::begin(shop_address);
    let scenario = &mut scenario_val;

    test_scenario::next_tx(scenario, shop_address);
    {
        playground::init_for_test(test_scenario::ctx(scenario));

    };
    test_scenario::next_tx(scenario, buyer);
    {
        // let shop_admin = test_scenario::take_from_sender<AdminCapability>(scenario);

        let mut shop : BookShop = test_scenario::take_shared(scenario);
        let mut payment : Coin<SUI> = coin::mint_for_testing(100, test_scenario::ctx(scenario));
        
        playground::buy_book(&mut shop, &mut payment, test_scenario::ctx(scenario));
       

    
        debug::print(&payment);
        
        // Clean up
        test_scenario::return_shared(shop);
        coin::burn_for_testing(payment);


    };
    test_scenario::next_tx(scenario, buyer);
    {
        assert!(test_scenario::has_most_recent_for_sender<Book>(scenario), 4);
    };


    test_scenario::end(scenario_val);

}


