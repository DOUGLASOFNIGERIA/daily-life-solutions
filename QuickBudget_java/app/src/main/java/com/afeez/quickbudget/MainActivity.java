package com.afeez.quickbudget;

import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;

import java.text.NumberFormat;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

public class MainActivity extends AppCompatActivity {

    private ExpenseStore store;
    private List<Expense> expenses = new ArrayList<>();
    private TextView txtTotal, txtBudget, txtHint, txtEmpty, txtMonth;
    private ProgressBar progressBudget;
    private LinearLayout listContainer;
    private EditText inputAmount, inputNote, inputBudget;
    private Spinner spinnerCategory;
    private final NumberFormat money = NumberFormat.getCurrencyInstance(new Locale("en", "NG"));

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        store = new ExpenseStore(this);
        expenses = store.load();
        money.setMaximumFractionDigits(0);

        txtTotal = findViewById(R.id.txtTotal);
        txtBudget = findViewById(R.id.txtBudget);
        txtHint = findViewById(R.id.txtHint);
        txtEmpty = findViewById(R.id.txtEmpty);
        txtMonth = findViewById(R.id.txtMonth);
        progressBudget = findViewById(R.id.progressBudget);
        listContainer = findViewById(R.id.listContainer);
        inputAmount = findViewById(R.id.inputAmount);
        inputNote = findViewById(R.id.inputNote);
        inputBudget = findViewById(R.id.inputBudget);
        spinnerCategory = findViewById(R.id.spinnerCategory);
        Button btnAdd = findViewById(R.id.btnAdd);
        Button btnSetBudget = findViewById(R.id.btnSetBudget);

        String[] cats = new String[]{"Food", "Transport", "Bills", "Health", "Shopping", "Family", "Other"};
        spinnerCategory.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, cats));

        txtMonth.setText(new SimpleDateFormat("MMMM yyyy", Locale.getDefault()).format(new Date()));
        double b = store.getBudget();
        if (b > 0) inputBudget.setText(String.valueOf((long) b));

        btnAdd.setOnClickListener(v -> addExpense());
        btnSetBudget.setOnClickListener(v -> setBudget());

        render();
    }

    private void addExpense() {
        String amtStr = inputAmount.getText().toString().trim();
        if (TextUtils.isEmpty(amtStr)) {
            Toast.makeText(this, "Enter an amount", Toast.LENGTH_SHORT).show();
            return;
        }
        double amount;
        try { amount = Double.parseDouble(amtStr); } catch (Exception e) { amount = 0; }
        if (amount <= 0) {
            Toast.makeText(this, "Amount must be greater than 0", Toast.LENGTH_SHORT).show();
            return;
        }
        String note = inputNote.getText().toString().trim();
        String cat = spinnerCategory.getSelectedItem().toString();
        Expense e = new Expense(UUID.randomUUID().toString(), cat, note, amount, System.currentTimeMillis());
        expenses.add(0, e);
        store.save(expenses);
        inputAmount.setText("");
        inputNote.setText("");
        render();
        Toast.makeText(this, "Expense added", Toast.LENGTH_SHORT).show();
    }

    private void setBudget() {
        String bStr = inputBudget.getText().toString().trim();
        double b = 0;
        if (!TextUtils.isEmpty(bStr)) {
            try { b = Double.parseDouble(bStr); } catch (Exception ignored) {}
        }
        store.setBudget(Math.max(0, b));
        render();
        Toast.makeText(this, "Budget updated", Toast.LENGTH_SHORT).show();
    }

    private void render() {
        double total = ExpenseStore.monthTotal(expenses);
        double budget = store.getBudget();
        txtTotal.setText(money.format(total));
        if (budget > 0) {
            double left = budget - total;
            txtBudget.setText("Budget: " + money.format(budget) + " • Left: " + money.format(left));
            int pct = (int) Math.min(100, (total / budget) * 100);
            progressBudget.setProgress(pct);
            if (left < 0) {
                txtHint.setText("You are over budget by " + money.format(Math.abs(left)) + ". Pause non-essentials.");
                txtHint.setTextColor(getResources().getColor(R.color.danger));
            } else if (pct >= 80) {
                txtHint.setText("Careful: you've used " + pct + "% of your budget.");
                txtHint.setTextColor(getResources().getColor(R.color.amber));
            } else {
                txtHint.setText("On track. " + pct + "% of budget used.");
                txtHint.setTextColor(getResources().getColor(R.color.text_muted));
            }
        } else {
            txtBudget.setText("Budget: not set");
            progressBudget.setProgress(0);
            txtHint.setText("Set a monthly budget to track your limit.");
            txtHint.setTextColor(getResources().getColor(R.color.text_muted));
        }

        listContainer.removeAllViews();
        txtEmpty.setVisibility(expenses.isEmpty() ? View.VISIBLE : View.GONE);
        SimpleDateFormat fmt = new SimpleDateFormat("MMM d, h:mm a", Locale.getDefault());
        LayoutInflater inflater = LayoutInflater.from(this);
        int limit = Math.min(expenses.size(), 30);
        for (int i = 0; i < limit; i++) {
            Expense e = expenses.get(i);
            View row = inflater.inflate(R.layout.item_expense, listContainer, false);
            ((TextView) row.findViewById(R.id.itemTitle)).setText(e.category);
            String note = (e.note == null || e.note.isEmpty()) ? "No note" : e.note;
            ((TextView) row.findViewById(R.id.itemMeta)).setText(note + " • " + fmt.format(new Date(e.timestamp)));
            ((TextView) row.findViewById(R.id.itemAmount)).setText(money.format(e.amount));
            row.setOnLongClickListener(v -> {
                new AlertDialog.Builder(this)
                        .setTitle("Delete expense")
                        .setMessage("Remove this " + money.format(e.amount) + " expense?")
                        .setPositiveButton("Delete", (d, w) -> { expenses.remove(e); store.save(expenses); render(); })
                        .setNegativeButton("Cancel", null)
                        .show();
                return true;
            });
            listContainer.addView(row);
        }
    }
}
