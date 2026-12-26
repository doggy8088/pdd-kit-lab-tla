---- MODULE Refund ----
EXTENDS Naturals

CONSTANTS Requests, Balance, Amount

VARIABLES remaining, paidOut, state

Init ==
  /\ remaining = Balance
  /\ paidOut = 0
  /\ state = [r \in Requests |-> "new"]

\* 檢查與扣款在同一步完成。
Refund(r) ==
  /\ state[r] = "new"
  /\ Amount <= remaining
  /\ paidOut' = paidOut + Amount
  /\ remaining' = remaining - Amount
  /\ state' = [state EXCEPT ![r] = "done"]

Next == \E r \in Requests : Refund(r)

NeverOverRefund == paidOut <= Balance
====
