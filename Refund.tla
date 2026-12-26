---- MODULE Refund ----
EXTENDS Naturals

CONSTANTS Requests, Balance, Amounts

VARIABLES remaining, paidOut, state

Init ==
  /\ remaining = Balance
  /\ paidOut = 0
  /\ state = [r \in Requests |-> "new"]

\* 檢查與扣款在同一步完成。
Refund(r, amount) ==
  /\ state[r] = "new"
  /\ amount <= remaining
  /\ paidOut' = paidOut + amount
  /\ remaining' = remaining - amount
  /\ state' = [state EXCEPT ![r] = "done"]

\* 餘額不足就拒絕，金額維持不變。
Reject(r, amount) ==
  /\ state[r] = "new"
  /\ amount > remaining
  /\ state' = [state EXCEPT ![r] = "rejected"]
  /\ UNCHANGED <<remaining, paidOut>>

Next == \E r \in Requests, amount \in Amounts : Refund(r, amount) \/ Reject(r, amount)

NeverOverRefund == paidOut <= Balance

\* 錢不會憑空出現或消失。
MoneyConserved == remaining + paidOut = Balance
====
