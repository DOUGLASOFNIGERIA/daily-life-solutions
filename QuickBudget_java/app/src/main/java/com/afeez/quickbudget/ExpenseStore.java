package com.afeez.quickbudget;

import android.content.Context;
import android.content.SharedPreferences;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;

import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.List;

public class ExpenseStore {
    private static final String PREF = "quickbudget";
    private static final String KEY_EXPENSES = "expenses";
    private static final String KEY_BUDGET = "budget";
    private final SharedPreferences prefs;
    private final Gson gson = new Gson();

    public ExpenseStore(Context context) {
        prefs = context.getSharedPreferences(PREF, Context.MODE_PRIVATE);
    }

    public List<Expense> load() {
        String json = prefs.getString(KEY_EXPENSES, "[]");
        Type type = new TypeToken<ArrayList<Expense>>() {}.getType();
        List<Expense> list = gson.fromJson(json, type);
        if (list == null) list = new ArrayList<>();
        Collections.sort(list, (a, b) -> Long.compare(b.timestamp, a.timestamp));
        return list;
    }

    public void save(List<Expense> expenses) {
        prefs.edit().putString(KEY_EXPENSES, gson.toJson(expenses)).apply();
    }

    public double getBudget() {
        return Double.longBitsToDouble(prefs.getLong(KEY_BUDGET, Double.doubleToLongBits(0.0)));
    }

    public void setBudget(double budget) {
        prefs.edit().putLong(KEY_BUDGET, Double.doubleToLongBits(budget)).apply();
    }

    public static double monthTotal(List<Expense> expenses) {
        Calendar now = Calendar.getInstance();
        int m = now.get(Calendar.MONTH);
        int y = now.get(Calendar.YEAR);
        double sum = 0;
        for (Expense e : expenses) {
            Calendar c = Calendar.getInstance();
            c.setTimeInMillis(e.timestamp);
            if (c.get(Calendar.MONTH) == m && c.get(Calendar.YEAR) == y) {
                sum += e.amount;
            }
        }
        return sum;
    }
}
