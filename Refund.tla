---- MODULE Refund ----
EXTENDS Naturals

CONSTANTS Requests, Balance, Amount

VARIABLES remaining, paidOut, state

Init ==
  /\ remaining = Balance
  /\ paidOut = 0
  /\ state = [r \in Requests |-> "new"]

\* 先檢查餘額。
Check(r) ==
  /\ state[r] = "new"
  /\ Amount <= remaining
  /\ state' = [state EXCEPT ![r] = "checked"]
  /\ UNCHANGED <<remaining, paidOut>>

\* 之後才扣款並退費。
Pay(r) ==
  /\ state[r] = "checked"
  /\ paidOut' = paidOut + Amount
  /\ remaining' = IF remaining >= Amount THEN remaining - Amount ELSE 0
  /\ state' = [state EXCEPT ![r] = "done"]

Next == \E r \in Requests : Check(r) \/ Pay(r)

NeverOverRefund == paidOut <= Balance
====
