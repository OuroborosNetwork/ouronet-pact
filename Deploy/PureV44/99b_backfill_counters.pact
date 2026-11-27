;; ===========================================================================================
;; OURONET DEPLOY -- ROUND V44, file 99b
;; INITIALISE THE MEMBER COUNTERS -- ONE CALL PER FVT.  *** RUN LAST, AFTER 99a. ***
;; ===========================================================================================
;; THIS FILE TAKES A PAYLOAD:   data = { "patron": "<a funded STANDARD Ouronet account>" }
;; It is the ONLY transaction in the round that needs one, which is why it is its own file.
;;
;; THE PATRON MUST BE A STANDARD ACCOUNT. `IGNIS::XE_CollectIgnis` refuses a smart account as a
;; gasless patron -- owner ruling, enforced since 2026-09-15 -- with the single hardcoded
;; exception `GOV|DALOS|SC_NAME` that the Ouroboros daily minter uses.
;;
;; ------------------------------------------------------------------------------------------
;; HOW TO SEND IT, AND IT DEPENDS ON WHO PAYS THE KADENA GAS
;; ------------------------------------------------------------------------------------------
;; SELF-FUNDED (you pay gas, you sign): send this file as one transaction. Six forms, fine.
;;
;; GAS-STATION FUNDED: send each line as its OWN transaction, one top-level form each, with no
;; namespace line. `DALOS.GAS_PAYER` Case 1 accepts EXACTLY ONE top-level form beginning
;; `(ouronet-ns.TS` -- a file with six forms falls through to Case 3, which demands
;; `(namespace "ouronet-ns")` then a `TS01-C1.DPTF|C_Transmute` IGNIS donation, and is refused
;; with the unhelpful "Payable Modules / form count not satisfied". The six calls are
;; INDEPENDENT -- no shared state, no ordering -- so splitting them costs nothing.
;;
;; ------------------------------------------------------------------------------------------
;; WITHOUT THIS THE FARM GATE REFUSES, BY DESIGN -- AND THAT IS NOT A FAULT
;; ------------------------------------------------------------------------------------------
;; FVT|T|MemberCounts is empty, so every FVT default-reads 0 enabled / 0 disabled against a
;; non-zero member-link-count. The coherence check fails and UEV_FarmMembershipOk refuses
;; admission -- naming this call in its error -- rather than reading the 0 as "no members yet"
;; and letting a second score in unlatched.
;;
;; That FAIL-CLOSED window is deliberate, and it is the half of the mirror guarantee the REPL
;; cannot test: a from-scratch fixture never has uninitialised counters. This file is its other
;; half. SKIPPING IT DOES NOT BREAK A FARM -- it leaves farms CLOSED until it runs, and any
;; account can run it later.
;;
;; PERMISSIONLESS AND IDEMPOTENT: it DERIVES both counts from the membership and writes what it
;; found, so the worst outcome of running it -- twice, or by a stranger -- is that they become
;; correct. Re-run it freely; a failed line costs nothing but the gas.
;;
;; THE IDS ARE A CONVENIENCE, NOT A SPECIFICATION. They are the live aggregators as of
;; 2026-11-25. Re-read the list if this round is sent later: an FVT missing from it is not
;; corrupted, it is merely still closed, and one call fixes it whenever anyone notices.
;; ===========================================================================================

(ouronet-ns.TS02-C3.AQP-FVT|CC_RecomputeMemberCounts (read-string "patron") "OuroLpFarm-x_P-KU2bWWt9")
(ouronet-ns.TS02-C3.AQP-FVT|CC_RecomputeMemberCounts (read-string "patron") "SilverStoaLpFarm-TauC554dYjI9")
(ouronet-ns.TS02-C3.AQP-FVT|CC_RecomputeMemberCounts (read-string "patron") "CustodiansVault-ps_bB-76OYCJ")
(ouronet-ns.TS02-C3.AQP-FVT|CC_RecomputeMemberCounts (read-string "patron") "UnityVault-g7T0BfIwYqWN")
(ouronet-ns.TS02-C3.AQP-FVT|CC_RecomputeMemberCounts (read-string "patron") "VestaMakerVault-u-w5Z6mfnao2")
(ouronet-ns.TS02-C3.AQP-FVT|CC_RecomputeMemberCounts (read-string "patron") "StoicismVault-VbI5pmK2CWEf")
