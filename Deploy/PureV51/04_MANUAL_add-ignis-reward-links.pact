;; ===========================================================================================
;; OURONET -- ADD THE IGNIS REWARD LANE TO FIVE FVTS.  *** RUN THIS FOURTH, after 03. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Five calls into the already-deployed AQP-FVT module, via its Talos
;; wrapper (TS02-C3), same shape `2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact`'s own
;; `C_Step12b_AddLateFvtRewardLinks` uses to register a reward token on an EXISTING FVT.
;;
;; WHY THIS IS NOT OPTIONAL. AA_IgnisDistributorLeg injects IGNIS into five FVTs that have
;; never carried an IGNIS reward lane before (they already carry OURO and/or AURYN lanes from
;; the OURO Stage Two emission). `CC_Inject` refuses an amount for a reward-dptf-id with no
;; enabled link on the target FVT -- so the FIRST settlement attempt on any of these five legs
;; would abort if this step is skipped, exactly the trap `C_Step12b`'s own doc names: "an
;; employed score whose FVT has no enabled reward token makes every stake abort."
;;
;; NO SEPARATE C_ToggleRewardLink CALL NEEDED. A newly-added reward link is enabled BY
;; DEFAULT -- confirmed in RPS.XI_AddRewardLink, which inserts `reward-enabled: true` on every
;; new lane ("A NEW LANE IS BORN AT THE DEFAULT FLOOR"). C_Step12b's own precedent calls
;; C_AddRewardLink alone, nothing after it, for the same reason.
;;
;; PLAIN, NOT MULTIPLET. The fifth argument (`segmentation`) is `false` and the sixth
;; (`multiplet-family-id`) is `BAR` (U|CT.CT_BAR) for every lane -- IGNIS is an ordinary
;; single-token reward here, not a ladder's token-0.
;;
;; MUST RUN AFTER 01 (DSP's own IgnisDistributor submodule, which this bootstraps for, does
;; not strictly gate this file -- but running it before block 800,000 / before the cronoton is
;; registered is what keeps the first real firing from ever meeting a missing lane).
;;
;; SIGNING -- whatever satisfies each target FVT's OWN ownership chain
;; (UEV_ExecutorIzFvtOwner + the owner-konto's account guard), same signer set
;; `C_Step12b_AddLateFvtRewardLinks` already uses for these same five entities (all five were
;; created and configured by AQP-BOOT under the Demiurgoi/DALOS RemoteDalosGov mechanism, so
;; the Demiurgoi keyset that signs every other manual step in this round is sufficient).
;;
;; AFTERWARDS, confirm each lane landed (expect `true` x 5):
;;     (map (lambda (f) (ouronet-ns.AQP-FVT.UR_FVT-RG|RewardEnabled f (ouronet-ns.DALOS.UR_IgnisID)))
;;          [ "CustodiansVault-ps_bB-76OYCJ" "SnakesTreasury-x_P-KU2bWWt9"
;;            "CompanySharesTreasury-x_P-KU2bWWt9" "OuroLpFarm-x_P-KU2bWWt9"
;;            "SubsidiaryTreasury-x_P-KU2bWWt9" ])
;; ===========================================================================================

(namespace "ouronet-ns")

(let
    (
        (patron:string (ouronet-ns.DALOS.GOV|DALOS|SC_NAME))
        (ignis-id:string (ouronet-ns.DALOS.UR_IgnisID))
        (bar:string (ouronet-ns.U|CT.CT_BAR))
        (targets:[string]
            [ "CustodiansVault-ps_bB-76OYCJ"
              "SnakesTreasury-x_P-KU2bWWt9"
              "CompanySharesTreasury-x_P-KU2bWWt9"
              "OuroLpFarm-x_P-KU2bWWt9"
              "SubsidiaryTreasury-x_P-KU2bWWt9" ]
        )
    )
    (map
        (lambda (fvt-id:string)
            (ouronet-ns.TS02-C3.AQP-FVT|C_AddRewardLink
                patron (ouronet-ns.AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id ignis-id false bar))
        targets)
)
