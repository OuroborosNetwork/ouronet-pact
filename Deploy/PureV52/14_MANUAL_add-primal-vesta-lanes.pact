;; ===========================================================================================
;; OURONET -- ADD THE PRIMAL VESTA DOMINANCE LANE TO THE FVTS.
;; *** RUN THIS FOURTEENTH, after 13. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Calls into the already-deployed AQP-FVT via its Talos wrapper, the same
;; shape `AQP-BOOT::C_Step12b_AddLateFvtRewardLinks` and
;; `Deploy/PureV51/04_MANUAL_add-ignis-reward-links.pact` use to register a reward token on an
;; EXISTING FVT -- with one difference that is the whole point of this round.
;;
;; THE SIGNATURE CHANGED THIS ROUND, and a lane added with the old one is not a dominance lane:
;;
;;   PureV51 (6 args):  C_AddRewardLink patron owner fvt-id  ignis-id              false bar
;;   PureV52 (7 args):  C_AddRewardLink patron owner fvt-id [primal raw condensed] false bar TRUE
;;                                                           ^^^^^^^^^^^^^^^^^^^^^        ^^^^
;;                                                           a LIST, not an id      dominance-split
;;
;; `[<lane token> <below-dominance token> <above-dominance token>]`, in that order.
;; `UEV_RewardLinkShape` refuses every wrong shape at the door: one token with the flag set,
;; three without it, a repeat, a ladder family, or a splitee that was never issued. The last of
;; those is the one that matters here -- without it a lane naming a phantom token accepts every
;; inject and then fails at the FIRST USER'S COLLECT, with rewards already accrued and no way
;; to pay them.
;;
;; NO SEPARATE ToggleRewardLink CALL. A new lane is born ENABLED (`RPS.XI_AddRewardLink`
;; inserts `reward-enabled: true`), same as PureV51's five.
;;
;; ------------------------------------------------------------------------------------------
;; FOUR TARGETS, NOT FIVE, AND THE FIFTH IS NOT AN OVERSIGHT
;; ------------------------------------------------------------------------------------------
;; The design names five FVTs, with the emission split 6 / 13 / 20 / 27 / 34. Measured against
;; mainnet 2026-12-01, with a live control:
;;
;;   UnityVault-g7T0BfIwYqWN         class 1   LIVE
;;   StoicismVault-VbI5pmK2CWEf      class 1   LIVE
;;   OuroLpFarm-x_P-KU2bWWt9         class 0   LIVE
;;   SilverStoaLpFarm-TauC554dYjI9   class 0   LIVE
;;   VestaMakerVault-u-wSZ6mfnao2    absent    *** DOES NOT EXIST ON CHAIN ***
;;
;; `VestaMakerVault` is created by `AQP-BOOT::C_Step16_CreateVestaVaults`, which has never been
;; run -- the same unbooted Vesta vertical that file 12 records as its prerequisite. Three
;; independent readers agree it is absent and agree `UnityVault` is present, so this is a
;; measurement and not a failed lookup.
;;
;; SO THE FIFTH LANE IS A SEPARATE, LATER TRANSACTION, and it is deliberately not stubbed here
;; with a placeholder id. Once the vertical is booted, add it with exactly the call below and
;; the vault's real id:
;;
;;   (ouronet-ns.TS02-C3.AQP-FVT|C_AddRewardLink
;;       patron (ouronet-ns.AQP-FVT.UR_FVT|OwnerKonto <vesta-maker-id>) <vesta-maker-id>
;;       [primal raw condensed] false bar true)
;;
;; THE EMISSION MUST AGREE WITH THE LANES THAT EXIST. VestaMaker's 13% has nowhere to go until
;; its lane exists, exactly as Unity's 6% has nowhere to go before block 1,000,000 -- which the
;; design already handles as a no-op leg that is neither minted nor redistributed. The minter
;; is not part of this round; when it is built, its legs must be keyed off lanes that exist,
;; not off the five-way table.
;;
;; IDS ARE READ FROM THE FORGE CONFIG, NOT RE-DERIVED. File 13 wrote them, so `UDC_Makeid` is
;; never called here -- it would return different strings in this block. That is also why this
;; file can safely be a separate transaction while file 13 could not be split.
;;
;; SIGNING -- whatever satisfies each target FVT's own ownership chain
;; (`UEV_ExecutorIzFvtOwner` plus the owner-konto's account guard). All four were created and
;; configured by AQP-BOOT under the Demiurgoi/DALOS RemoteDalosGov mechanism, so the Demiurgoi
;; keyset that signs every other manual step in this round is sufficient.
;;
;; AFTERWARDS, confirm each lane landed AND that it is a DOMINANCE lane rather than a plain one
;; -- the second question is the one a `RewardEnabled` check cannot answer:
;;     (let ((p (ouronet-ns.DSP.UR_VestaPrimalId)))
;;       (map (lambda (f)
;;              [ (ouronet-ns.AQP-FVT.UR_FVT-RG|RewardEnabled f p)        ;; -> true
;;                (ouronet-ns.RPS.UR_FVT-RG|RewardKind f p)               ;; -> DOMINANCE_SPLIT
;;                (ouronet-ns.RPS.UR_FVT-RG|BelowDptfId f p)              ;; -> RVESTA-...
;;                (ouronet-ns.RPS.UR_FVT-RG|AboveDptfId f p) ])           ;; -> CVESTA-...
;;            [ "UnityVault-g7T0BfIwYqWN" "StoicismVault-VbI5pmK2CWEf"
;;              "OuroLpFarm-x_P-KU2bWWt9" "SilverStoaLpFarm-TauC554dYjI9" ]))
;; ===========================================================================================

(namespace "ouronet-ns")

(let
    (
        (patron:string (DALOS.GOV|DALOS|SC_NAME))
        (bar:string    (U|CT.CT_BAR))
        ;;READ BACK, NOT RE-DERIVED. File 12 is the only thing that can know these.
        (lane:[string] [ (DSP.UR_VestaPrimalId)
                         (DSP.UR_VestaRawId)
                         (DSP.UR_VestaCondensedId) ])
        (targets:[string]
            [ "UnityVault-g7T0BfIwYqWN"
              "StoicismVault-VbI5pmK2CWEf"
              "OuroLpFarm-x_P-KU2bWWt9"
              "SilverStoaLpFarm-TauC554dYjI9" ]
        )
    )
    (map
        (lambda (fvt-id:string)
            (TS02-C3.AQP-FVT|C_AddRewardLink
                patron (AQP-FVT.UR_FVT|OwnerKonto fvt-id) fvt-id
                lane false bar true))
        targets)
)
