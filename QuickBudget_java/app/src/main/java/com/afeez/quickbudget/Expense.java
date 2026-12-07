package com.afeez.quickbudget;

public class Expense {
    public String id;
    public String category;
    public String note;
    public double amount;
    public long timestamp;

    public Expense(String id, String category, String note, double amount, long timestamp) {
        this.id = id;
        this.category = category;
        this.note = note;
        this.amount = amount;
        this.timestamp = timestamp;
    }
}
