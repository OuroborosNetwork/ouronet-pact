;; ===========================================================================================
;; OURONET -- THE FIFTH PRIMAL VESTA LANE: VestaMakerVault.
;; *** RUN THIS EIGHTEENTH, after 13. STANDALONE -- it can be sent on its own at any time. ***
;; ===========================================================================================
;; WHY THIS IS A SEPARATE FILE AND NOT A FIFTH LINE IN 14
;;
;; File 14 has already RUN. Adding the target there would mean re-sending it, and
;; `AQP-FVT|C_AddRewardLink` refuses a lane that already exists -- so the re-send would abort on
;; the first of the four and never reach the fifth. A transaction is atomic; there is no
;; "it will skip the ones that are done".
;;
;; ------------------------------------------------------------------------------------------
;; WHY VestaMakerVault WAS MISSED, WHICH IS THE PART WORTH RECORDING
;; ------------------------------------------------------------------------------------------
;; File 14's header and `README.md` both stated -- AS A MEASUREMENT, WITH A LIVE CONTROL -- that
;; the fifth vault did not exist and was "created by the unbooted AQP-BOOT Step 16". It was a
;; lookup against an id that does not exist: `VestaMakerVault-u-w`**`S`**`Z6mfnao2`, a capital S
;; where the real id carries the digit `5`.
;;
;; A CONTROL PROVES THE PROBE CAN SEE SOMETHING. It never proves the id you asked about is the
;; id that exists, and three readers agreeing about an absent string agree about nothing. The
;; question "does this exist" is answered by ENUMERATION: `(keys ouronet-ns.AQP-FVT.FVT|T)`
;; returns 14 FVTs, and TWO of them are Vesta vaults --
;;   VestaMakerVault-u-w5Z6mfnao2    score entity VestaPower-yyjX6W3vjtLJ
;;   VestaMinerVault-u-w5Z6mfnao2    score entity UnifiedMiningIndex-yyjX6W3vjtLJ
;; Both class 1, both owned by EXOD. See HOW-DEPLOY-ROUNDS-WORK.md 5d.
;;
;; ------------------------------------------------------------------------------------------
;; ONLY VestaMaker. NOT VestaMiner.
;; ------------------------------------------------------------------------------------------
;; The VESTA emission splits across FIVE aggregators -- UnityVault 6%, VestaMakerVault 13%,
;; StoicismVault 20%, OuroLpFarm 27%, SilverStoaLpFarm 34%. VestaMakerVault is the one this
;; round missed. VestaMinerVault is a different thing: it is where VESTA is STAKED and weighed
;; by the Unified Mining Index (transaction 17), not where VESTA is EARNED, and it carries a
;; WSTOA lane rather than a Primal one. Adding a Primal lane there is a product decision nobody
;; has taken, so it is not taken here.
;;
;; ------------------------------------------------------------------------------------------
;; THE IDS ARE READ BACK, NOT WRITTEN
;; ------------------------------------------------------------------------------------------
;; `DSP.UR_Vesta*Id` returns what transaction 13 actually configured, which is the only thing
;; that can be right. Confirmed live 2026-12-01:
;;   primal    PVESTA-U5CAW3ZhwPuD
;;   raw       RVESTA-U5CAW3ZhwPuD      (the BELOW splitee)
;;   condensed CVESTA-U5CAW3ZhwPuD      (the ABOVE splitee)
;; and the four existing lanes read back `reward-kind = DOMINANCE_SPLIT` with exactly those two
;; splitees. This file hands the same triple to the same entrypoint, so the fifth lane cannot
;; differ in shape from the four.
;;
;; `dominance-split` is the trailing `true`. Without it the lane would be created PLAIN and pay
;; Primal VESTA straight to collectors -- a token with no door in the forge, which every
;; assertion in the tree would accept.
;;
;; SIGNER -- EXOD, who owns VestaMakerVault (read from `UR_FVT|OwnerKonto`, not assumed).
;; Patron is the gasless account: `C_AddRewardLink` is IGNIS-priced with no STOA leg.
;;
;; AFTERWARDS -- the fifth lane must read back like the other four:
;;   (ouronet-ns.RPS.UR_FVT-RG|RewardKind   "VestaMakerVault-u-w5Z6mfnao2" "PVESTA-U5CAW3ZhwPuD")
;;     -> "DOMINANCE_SPLIT"
;;   (ouronet-ns.RPS.UR_FVT-RG|BelowDptfId  "VestaMakerVault-u-w5Z6mfnao2" "PVESTA-U5CAW3ZhwPuD")
;;     -> "RVESTA-U5CAW3ZhwPuD"
;;   (ouronet-ns.RPS.UR_FVT-RG|AboveDptfId  "VestaMakerVault-u-w5Z6mfnao2" "PVESTA-U5CAW3ZhwPuD")
;;     -> "CVESTA-U5CAW3ZhwPuD"
;; ===========================================================================================

(namespace "ouronet-ns")

(let
    (
        (patron:string (DALOS.GOV|DALOS|SC_NAME))
        (bar:string    (U|CT.CT_BAR))
        (fvt-id:string "VestaMakerVault-u-w5Z6mfnao2")
        ;;READ BACK, NOT RE-DERIVED. Transaction 13 is the only thing that can know these.
        (lane:[string] [ (DSP.UR_VestaPrimalId)
                         (DSP.UR_VestaRawId)
                         (DSP.UR_VestaCondensedId) ])
    )
    (TS02-C3.AQP-FVT|C_AddRewardLink
        patron (AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id
        lane false bar true)
)
