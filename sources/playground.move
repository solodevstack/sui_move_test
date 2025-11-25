
module playground::playground;
use sui::coin::{Self, Coin};
use sui::object::{Self, UID};
use sui::balance::{Self, Balance};
use std::string::{Self, String};
use sui::sui::SUI;
use sui::coin::into_balance;
use sui::coin::balance_mut;
use sui::coin::from_balance;
use sui::coin::balance;
use sui::coin::take;




public struct BookShop has key {
    id : UID,
    balance : Balance<SUI>, 
    book_price: u64,
    shop_address: address
}
 public struct Book has key  {
    id : UID,
    title : String,
    author : String,
   
 }

 public struct AdminCapability has key  {
    id : UID,
 }



fun init(ctx : &mut TxContext) {

    transfer::share_object(
        BookShop {
            id : object::new(ctx),
            balance : balance::zero(),
            book_price : 10,
            shop_address: @shop_address
        }, 
    );
    let admin_cap = AdminCapability {
        id : object::new(ctx),
    };
transfer::transfer(admin_cap,ctx.sender() );
}

public fun buy_book(shop : &mut  BookShop, payment : &mut Coin<SUI>, ctx : &mut TxContext) {
     assert!(coin::value(payment) >= shop.book_price, 1);

    let coin_pay = coin::balance_mut(payment);
   
    let paid = balance::split(coin_pay, shop.book_price);

      balance::join(&mut shop.balance, paid);

      transfer::transfer(
        Book {
            id : object::new(ctx),

            title : b"The Great Gatsby".to_string(),

            author :  b"Gatsby".to_string(),
        },
        ctx.sender()
    );


}
   #[allow(lint(self_transfer))]
public fun sell_to_bookshop(book: Book,shop: &mut BookShop, ctx : &mut TxContext){

    let book_balance_refund = take(&mut shop.balance, shop.book_price, ctx);

    transfer::transfer(book, @shop_address);
    transfer::public_transfer(book_balance_refund, ctx.sender())



}

public fun get_book_price(shop: &BookShop): u64 {
    shop.book_price
}
public fun get_shop_balance(shop: &BookShop): u64 {
    balance::value(&shop.balance)
}

#[test_only]
public fun init_for_test(ctx : &mut TxContext) {
    init(ctx)
}

