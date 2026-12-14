package com.medistock.model;

public class Medicine {
    private int id, quantity;
    private String name, category, batch, expiry;
    private double price;

    public Medicine(int id, String name, String category, String batch,
                    int quantity, double price, String expiry) {
        this.id=id; this.name=name; this.category=category; this.batch=batch;
        this.quantity=quantity; this.price=price; this.expiry=expiry;
    }
    public int getId(){return id;} public int getQuantity(){return quantity;}
    public String getName(){return name;} public String getCategory(){return category;}
    public String getBatch(){return batch;} public String getExpiry(){return expiry;}
    public double getPrice(){return price;}
}