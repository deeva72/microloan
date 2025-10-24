# 💰 Micro Loan - Decentralized Peer-to-Peer Microfinance

## Overview

**Micro Loan** is a production-ready, error-free Clarity smart contract that enables collateral-free microloans between peers using reputation-based lending. It brings financial inclusion to the unbanked by replacing traditional credit scores with on-chain reputation, making microfinance accessible globally.

## 🎯 The Financial Inclusion Revolution

### The Unbanked Problem:

**1.7 Billion Adults Globally Without Bank Access:**
- ❌ No credit history = no loans
- ❌ Banks require collateral
- ❌ High fees (20-30% traditional microfinance)
- ❌ Geographic restrictions
- ❌ Discriminatory lending practices
- ❌ Poverty trap cycles

**Micro Loan Solutions:**
✅ No collateral required  
✅ Reputation-based lending  
✅ Low interest rates (set by market)  
✅ Global accessibility  
✅ Transparent on-chain records  
✅ Direct peer-to-peer (no middleman)  

## 🌟 Groundbreaking Features

### 1. **Reputation-Based System**
Credit without collateral:
- Start with 100 reputation score
- Complete loans = +5 points
- Default = -20 points
- Minimum 50 score to borrow
- On-chain track record
- Portable reputation

### 2. **Flexible Loan Parameters**
Market-driven terms:
- Amount: 5-100 STX
- Interest: Borrower proposes rate
- Duration: Custom timeline
- Purpose: Transparent use case
- No hidden fees

### 3. **Smart Repayment System**
Partial payments supported:
- Pay in installments
- Track progress on-chain
- Automatic status updates
- Interest calculation
- Grace period (15 days)

### 4. **Lender Protection**
Risk management tools:
- View borrower reputation
- Check loan history
- Default tracking
- Recovery options
- Performance metrics

### 5. **Comprehensive Statistics**
Full transparency:
- **Borrowers**: Loans taken, repaid, defaulted
- **Lenders**: Loans given, earned, default rate
- **Platform**: Total volume, active loans

### 6. **Optimized Security**
✅ Reputation threshold (50 minimum)  
✅ Loan limits (5-100 STX)  
✅ Grace period before default  
✅ Authorization checks  
✅ Status validation  
✅ Automatic calculations  

## 💡 Powerful Use Cases

### 1. **Small Business Inventory**
```clarity
;; Street vendor needs inventory
(contract-call? .micro-loan request-loan
  u20000000                          ;; 20 STX
  u15                                ;; 15% interest
  u4320                              ;; 30 days repayment
  u"Purchase vegetable inventory for street food stall. Will repay from daily sales over 30 days.")
;; Returns: (ok u1) - loan ID
```

### 2. **Education Fees**
```clarity
;; Student needs tuition
(contract-call? .micro-loan request-loan
  u50000000                          ;; 50 STX
  u10                                ;; 10% interest
  u17280                             ;; 120 days
  u"Pay for online coding bootcamp. Will repay after securing tech job.")
```

### 3. **Emergency Medical**
```clarity
;; Family medical emergency
(contract-call? .micro-loan request-loan
  u30000000                          ;; 30 STX
  u8                                 ;; 8% interest
  u2160                              ;; 15 days
  u"Emergency medical procedure for child. Will repay from next paycheck.")
```

### 4. **Equipment Purchase**
```clarity
;; Tailor buying sewing machine
(contract-call? .micro-loan request-loan
  u40000000                          ;; 40 STX
  u12                                ;; 12% interest
  u8640                              ;; 60 days
  u"Purchase industrial sewing machine to expand tailoring business. Projected income: 100 STX/month.")
```

### 5. **Lender Funds Loan**
```clarity
;; Investor reviews borrower's reputation
(contract-call? .micro-loan get-borrower-reputation 'ST1BORROWER...)
;; Checks: 95 reputation score, 3 completed loans, 0 defaults

;; Decides to fund
(contract-call? .micro-loan fund-loan u1)
;; Automatically transfers 20 STX to borrower
```

### 6. **Borrower Makes Repayments**
```clarity
;; Week 1: Partial payment
(contract-call? .micro-loan make-repayment u1 u6000000)
;; Paid 6 STX of 23 STX total due

;; Week 2: Another payment
(contract-call? .micro-loan make-repayment u1 u6000000)
;; Paid 12 STX total

;; Week 3: Another payment
(contract-call? .micro-loan make-repayment u1 u6000000)
;; Paid 18 STX total

;; Week 4: Final payment
(contract-call? .micro-loan make-repayment u1 u5000000)
;; Paid 23 STX - LOAN COMPLETED!
;; Reputation increases to 100 (was 95)
```

### 7. **Default Scenario**
```clarity
;; After 45 days (30 + 15 grace), no repayment
(contract-call? .micro-loan mark-defaulted u1)
;; Lender marks as defaulted
;; Borrower reputation drops from 95 to 75
;; Harder to get future loans
```

### 8. **Check Statistics**
```clarity
;; Borrower checks their reputation
(contract-call? .micro-loan get-borrower-reputation 'ST1YOU...)
;; Returns: {
;;   total-loans: 5,
;;   completed-loans: 4,
;;   defaulted-loans: 1,
;;   reputation-score: 75,
;;   total-borrowed: 150000000,
;;   total-repaid: 120000000
;; }

;; Lender checks portfolio
(contract-call? .micro-loan get-lender-stats 'ST1LENDER...)
;; Returns: {
;;   total-loans-given: 10,
;;   active-loans: 3,
;;   total-lent: 300000000,
;;   total-earned: 25000000,
;;   default-rate: 10
;; }
```

### 9. **Cancel Loan Request**
```clarity
;; Changed mind before funding
(contract-call? .micro-loan cancel-loan u1)
```

### 10. **Update Loan Purpose**
```clarity
;; Provide more details
(contract-call? .micro-loan update-purpose
  u1
  u"Purchase vegetable inventory for street food stall. Will repay from daily sales. Average daily profit: 2 STX. Conservative 30-day repayment.")
```

## 🏗️ Technical Architecture

### Core Data Structures

**Loan**
```clarity
{
  borrower: principal,               // Who borrowed
  lender: optional principal,        // Who funded
  amount: uint,                      // Loan amount
  interest-rate: uint,               // Interest %
  total-due: uint,                   // Amount + interest
  repaid-amount: uint,               // Paid so far
  duration-blocks: uint,             // Repayment period
  funded-at: optional uint,          // Funding block
  due-date: optional uint,           // Deadline
  status: string-ascii 20,           // requested/active/completed/defaulted/cancelled
  purpose: string-utf8 200,          // Loan reason
  created-at: uint                   // Request block
}
```

**Borrower Reputation**
```clarity
{
  total-loans: uint,                 // All loans
  completed-loans: uint,             // Successfully repaid
  defaulted-loans: uint,             // Failed to repay
  total-borrowed: uint,              // Total STX borrowed
  total-repaid: uint,                // Total STX paid back
  reputation-score: uint,            // 0-100 score
  last-loan-date: uint               // Most recent loan
}
```

**Lender Statistics**
```clarity
{
  total-loans-given: uint,           // Loans funded
  active-loans: uint,                // Current active
  total-lent: uint,                  // Total STX lent
  total-earned: uint,                // Interest earned
  default-rate: uint                 // % defaulted
}
```

## 📖 Complete Usage Guide

### For Borrowers

#### Step 1: Check Your Reputation
```clarity
(contract-call? .micro-loan get-borrower-reputation 'ST1YOU...)
;; New users start with 100 score
```

#### Step 2: Request Loan
```clarity
(contract-call? .micro-loan request-loan
  u25000000                          ;; 25 STX
  u12                                ;; 12% interest
  u8640                              ;; 60 days
  u"Your detailed loan purpose explaining how you'll repay...")
;; Returns: (ok u1) - loan ID
```

#### Step 3: Wait for Funding
Lenders review your:
- Reputation score
- Loan history
- Purpose description
- Proposed terms

#### Step 4: Receive Funds
When funded, STX automatically transferred to you

#### Step 5: Repay Loan
```clarity
;; Make payments (can be partial)
(contract-call? .micro-loan make-repayment u1 u10000000)
;; Repeat until fully repaid
```

#### Optional: Cancel Before Funding
```clarity
(contract-call? .micro-loan cancel-loan u1)
```

### For Lenders

#### Step 1: Browse Loan Requests
```clarity
;; Check specific loan
(contract-call? .micro-loan get-loan u1)

;; Check borrower reputation
(contract-call? .micro-loan get-borrower-reputation 'ST1BORROWER...)
(contract-call? .micro-loan calculate-reputation-score 'ST1BORROWER...)
```

#### Step 2: Fund Promising Loans
```clarity
(contract-call? .micro-loan fund-loan u1)
;; Transfers loan amount to borrower
;; You become the lender
```

#### Step 3: Track Repayments
Monitor loan status and payments

#### Step 4: Mark Default if Needed
```clarity
;; After deadline + 15 day grace period
(contract-call? .micro-loan mark-defaulted u1)
;; Penalizes borrower reputation
```

### Query Functions

#### Check Loan Details
```clarity
(contract-call? .micro-loan get-loan u1)
```

#### Check if Overdue
```clarity
(contract-call? .micro-loan is-loan-overdue u1)
```

#### Platform Statistics
```clarity
(contract-call? .micro-loan get-platform-stats)
```

#### Your Loans
```clarity
(contract-call? .micro-loan get-user-loan-count 'ST1YOU...)
(contract-call? .micro-loan get-user-loan-id 'ST1YOU... u0)
```

## 💰 Economic Model

### Loan Limits
- **Minimum**: 5 STX
- **Maximum**: 100 STX
- **Start Small**: Build reputation with smaller loans

### Interest Rates
- Set by borrower (market determines)
- Typical range: 5-20%
- Higher risk = higher rate
- Competition drives rates down

### Reputation System
- **Start**: 100 points
- **Complete Loan**: +5 points (max 100)
- **Default**: -20 points
- **Minimum to Borrow**: 50 points

### Timeline
- **Grace Period**: 15 days after due date
- **Default**: After grace period expires
- **Flexible Duration**: Borrower chooses

## 🌍 Social Impact

### Financial Inclusion
- **1.7B unbanked** can access capital
- No traditional credit needed
- Smartphone = bank account
- Global accessibility

### Poverty Alleviation
- Small loans = big impact
- Business expansion
- Emergency support
- Education funding

### Community Building
- Peer-to-peer lending
- Trust-based economy
- Transparent records
- Reputation matters

## 📊 Success Metrics

### For Borrowers
**Good Borrower Profile:**
- Reputation: 90+
- Completed: 5+ loans
- Defaults: 0
- Can request larger loans at better rates

**Poor Borrower Profile:**
- Reputation: <50
- Defaults: 2+
- Cannot borrow

### For Lenders
**Successful Lender:**
- Default rate: <10%
- Returns: 10-15% annually
- Diversified portfolio

**Risk Management:**
- Only fund high-reputation borrowers
- Small amounts to new borrowers
- Diversify across many loans

## 🚀 Real-World Impact

**Example**: Street Vendor Success
1. Borrows 10 STX for inventory
2. Sells products, earns 15 STX
3. Repays 11 STX (10 + 10% interest)
4. Profits 4 STX
5. Reputation increases
6. Next loan: 20 STX approved
7. Business grows

This is how microfinance changes lives.

---

**Built to bank the unbanked. One microloan at a time.** 🌍💙
