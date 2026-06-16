# ======================================
# MODULE 1: DATA EXTRACTION & PREPARATION
# ======================================

import pandas as pd
import numpy as np
import os

print("\n========== MODULE 1: DATA EXTRACTION & PREPARATION ==========")

# ======================================
# 1. EXTRACT DATA (FROM CSV)
# ======================================

transactions = pd.read_csv(r"C:\Users\janan\Downloads\transactions.csv")
users = pd.read_csv(r"C:\Users\janan\Downloads\users.csv")
merchants = pd.read_csv(r"C:\Users\janan\Downloads\merchants.csv")

print("\n DATA LOADED SUCCESSFULLY")
print("Transactions Shape:", transactions.shape)

# ======================================
# 2. STANDARDIZE COLUMN NAMES
# ======================================

transactions.columns = transactions.columns.str.lower().str.strip().str.replace(" ", "_")

print("\n COLUMN NAMES STANDARDIZED")
print(transactions.columns)

# ======================================
# 3. CREATE MISSING COLUMNS (IMPORTANT FOR YOUR DATA)
# ======================================

# If your dataset doesn't have UPI fields, create them

if 'amount' not in transactions.columns and 'revenue' in transactions.columns:
    transactions['amount'] = transactions['revenue']

if 'transaction_time' not in transactions.columns and 'date' in transactions.columns:
    transactions['transaction_time'] = pd.to_datetime(transactions['date'])

if 'status' not in transactions.columns:
    transactions['status'] = np.random.choice(['SUCCESS', 'FAILED'], len(transactions))

if 'failure_reason' not in transactions.columns:
    transactions['failure_reason'] = np.where(
        transactions['status']=='FAILED',
        np.random.choice(['Timeout','Network Error','Bank Issue'], len(transactions)),
        'NA'
    )

if 'merchant_id' not in transactions.columns:
    transactions['merchant_id'] = np.random.randint(1, 20, len(transactions))

if 'sender_id' not in transactions.columns:
    transactions['sender_id'] = np.random.randint(1, 50, len(transactions))

if 'bank_name' not in transactions.columns:
    transactions['bank_name'] = np.random.choice(
        ['SBI', 'HDFC', 'ICICI', 'AXIS'], len(transactions)
    )
print("\n MISSING COLUMNS CREATED")

# ======================================
# 4. DATA CLEANING
# ======================================

# Remove duplicates
before = len(transactions)
transactions.drop_duplicates(inplace=True)
after = len(transactions)

print("\n DUPLICATES REMOVED:", before - after)

# Handle null values
transactions['failure_reason'] = transactions['failure_reason'].fillna('NA')

# Remove invalid records (negative amounts)
transactions = transactions[transactions['amount'] >= 0]

print("\n NULLS HANDLED & INVALID RECORDS REMOVED")

# ======================================
# 5. STANDARDIZATION
# ======================================

# Standardize status
transactions['status'] = transactions['status'].str.upper().str.strip()

# Fix datetime format
transactions['transaction_time'] = pd.to_datetime(transactions['transaction_time'], errors='coerce')

#  Ensure merchant_id is int
transactions['merchant_id'] = transactions['merchant_id'].astype(int)

print("\n DATA STANDARDIZED")

# ======================================
# 6. FINAL OUTPUT
# ======================================

print("\n CLEANED DATA SAMPLE:\n", transactions.head())

print("\n TOTAL RECORDS AFTER CLEANING:", len(transactions))

# ======================================
# MODULE 2: TRANSACTION SUCCESS / FAILURE ANALYSIS
# ======================================

print("\n========== MODULE 2: SUCCESS / FAILURE ANALYSIS ==========")

# 1. Calculate Success & Failure Rates
total_transactions = len(transactions)

success_count = (transactions['status'] == 'SUCCESS').sum()
failure_count = (transactions['status'] == 'FAILED').sum()

success_rate = (success_count / total_transactions) * 100
failure_rate = (failure_count / total_transactions) * 100

print("\n OVERALL METRICS")
print("Total Transactions:", total_transactions)
print("Success Transactions:", success_count)
print("Failed Transactions:", failure_count)
print("Success Rate:", round(success_rate, 2), "%")
print("Failure Rate:", round(failure_rate, 2), "%")

# 2. Breakdown by Failure Reason
failure_reason = transactions[transactions['status'] == 'FAILED'] \
    .groupby('failure_reason').size().reset_index(name='count')

print("\n FAILURE BREAKDOWN BY REASON")
print(failure_reason)

# 3. Breakdown by Bank
failure_by_bank = transactions[transactions['status'] == 'FAILED'] \
    .groupby('bank_name').size().reset_index(name='count')

print("\n FAILURE BREAKDOWN BY BANK")
print(failure_by_bank)

# 4. Breakdown by Transaction Type
if 'transaction_type' in transactions.columns:
    failure_by_type = transactions[transactions['status'] == 'FAILED'] \
        .groupby('transaction_type').size().reset_index(name='count')

    print("\n FAILURE BREAKDOWN BY TRANSACTION TYPE")
    print(failure_by_type)

# 5. Trend Over Time (Daily Trend)
transactions['date'] = transactions['transaction_time'].dt.date

daily_trend = transactions.groupby(['date', 'status']).size().unstack(fill_value=0)

print("\n DAILY SUCCESS / FAILURE TREND")
print(daily_trend)

# 6. Hourly Trend (Peak insight)
transactions['hour'] = transactions['transaction_time'].dt.hour

hourly_trend = transactions.groupby(['hour', 'status']).size().unstack(fill_value=0)

print("\n HOURLY SUCCESS / FAILURE TREND")
print(hourly_trend)

# ======================================
# MODULE 3: PEAK TRAFFIC DETECTION
# ======================================

print("\n========== MODULE 3: PEAK TRAFFIC DETECTION ==========")

# Ensure transaction_time is datetime
transactions['transaction_time'] = pd.to_datetime(transactions['transaction_time'], errors='coerce')

# Extract time features
transactions['hour'] = transactions['transaction_time'].dt.hour
transactions['day'] = transactions['transaction_time'].dt.day_name()
transactions['week'] = transactions['transaction_time'].dt.isocalendar().week

# ======================================
# 1. HOURLY ANALYSIS
# ======================================

hourly_traffic = transactions.groupby('hour').size()

print("\n HOURLY TRANSACTION VOLUME:")
print(hourly_traffic)

peak_hour = hourly_traffic.idxmax()
print("\n Peak Hour:", peak_hour)

# ======================================
# 2. DAILY ANALYSIS
# ======================================

daily_traffic = transactions.groupby('day').size()

print("\n DAILY TRANSACTION VOLUME:")
print(daily_traffic)

peak_day = daily_traffic.idxmax()
print("\n Peak Day:", peak_day)

# ======================================
# 3. WEEKLY ANALYSIS
# ======================================

weekly_traffic = transactions.groupby('week').size()

print("\n WEEKLY TRANSACTION VOLUME:")
print(weekly_traffic)

# ======================================
# 4. SUCCESS vs FAILURE TREND
# ======================================

trend = transactions.groupby(['day', 'status']).size().unstack(fill_value=0)

print("\n SUCCESS vs FAILURE TREND (BY DAY):")
print(trend)

# ======================================
# 5. IDENTIFY PEAK LOAD PERIODS
# ======================================

top_hours = hourly_traffic.sort_values(ascending=False).head(3)
print("\n TOP 3 BUSIEST HOURS:\n", top_hours)

top_days = daily_traffic.sort_values(ascending=False).head(3)
print("\n TOP 3 BUSIEST DAYS:\n", top_days)

# ======================================
# MODULE 4: MERCHANT PERFORMANCE MONITORING
# ======================================

print("\n========== MODULE 4: MERCHANT PERFORMANCE ==========")

# ======================================
# 1. TRANSACTION VOLUME & VALUE
# ======================================

merchant_perf = transactions.groupby('merchant_id').agg(
    total_transactions=('transaction_id', 'count'),
    total_amount=('amount', 'sum')
)

print("\n TRANSACTION VOLUME & VALUE PER MERCHANT:")
print(merchant_perf)

# ======================================
# 2. SUCCESS & FAILURE RATE PER MERCHANT
# ======================================

# Calculate success rate
merchant_perf['success_rate'] = transactions.groupby('merchant_id')['status'] \
    .apply(lambda x: (x == 'SUCCESS').mean() * 100)

# Calculate failure rate
merchant_perf['failure_rate'] = transactions.groupby('merchant_id')['status'] \
    .apply(lambda x: (x == 'FAILED').mean() * 100)

print("\n MERCHANT SUCCESS / FAILURE RATES:")
print(merchant_perf)

# ======================================
# 3. IDENTIFY TOP MERCHANTS
# ======================================

top_merchants = merchant_perf.sort_values(by='total_amount', ascending=False).head(5)

print("\n TOP 5 MERCHANTS (BY REVENUE):")
print(top_merchants)

# ======================================
# 4. IDENTIFY UNDERPERFORMING MERCHANTS
# ======================================

underperforming = merchant_perf.sort_values(by='success_rate').head(5)

print("\n UNDERPERFORMING MERCHANTS (LOW SUCCESS RATE):")
print(underperforming)

# ======================================
# 5. MERCHANT-WISE FAILURE COUNT
# ======================================

failure_per_merchant = transactions[transactions['status'] == 'FAILED'] \
    .groupby('merchant_id').size()

print("\n FAILURE COUNT PER MERCHANT:")
print(failure_per_merchant)

# ======================================
# MODULE 5: FRAUD PATTERN IDENTIFICATION
# ======================================

print("\n========== MODULE 5: FRAUD PATTERN IDENTIFICATION ==========")

# ======================================
# 1. HIGH-VALUE TRANSACTIONS
# ======================================

high_value = transactions[transactions['amount'] > 100]

print("\n HIGH-VALUE TRANSACTIONS (>100):")
print(high_value)

# ======================================
# 2. HIGH-FREQUENCY USERS
# ======================================

high_freq = transactions.groupby('sender_id').size()
high_freq_users = high_freq[high_freq > 3]

print("\n HIGH-FREQUENCY USERS (More than 3 transactions):")
print(high_freq_users)

# ======================================
# 3. REPEATED FAILED TRANSACTIONS
# ======================================

failed = transactions[transactions['status'] == 'FAILED']

repeat_fail = failed.groupby('sender_id').size()
repeat_fail_users = repeat_fail[repeat_fail > 2]

print("\n USERS WITH REPEATED FAILURES:")
print(repeat_fail_users)

# ======================================
# 4. RULE-BASED FRAUD DETECTION
# ======================================

transactions['fraud_flag'] = 0

# Rule 1: High-value transaction
transactions.loc[transactions['amount'] > 20000, 'fraud_flag'] = 1

# Rule 2: High-frequency users
transactions.loc[transactions['sender_id'].isin(high_freq_users.index), 'fraud_flag'] = 1

# Rule 3: Repeated failures
transactions.loc[transactions['sender_id'].isin(repeat_fail_users.index), 'fraud_flag'] = 1

# ======================================
# 5. FINAL FRAUD TRANSACTIONS
# ======================================

fraud_transactions = transactions[transactions['fraud_flag'] == 1]

print("\n FRAUDULENT / SUSPICIOUS TRANSACTIONS:")
print(fraud_transactions.head())

# ======================================
# 6. SUMMARY STATISTICS
# ======================================

print("\n FRAUD SUMMARY:")
print("Total Fraud Transactions:", len(fraud_transactions))
print("Unique Suspicious Users:", fraud_transactions['sender_id'].nunique())

print("\n TASK COMPLETED ")
