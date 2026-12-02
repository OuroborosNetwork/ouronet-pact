;; ===========================================================================================
;; OURONET -- ISSUE THE THREE VESTA TOKENS AND ARM THE FORGE.
;; *** RUN THIS THIRTEENTH, after 12. ONE TRANSACTION, AND IT HAS TO BE ONE. ***
;; ===========================================================================================
;; NOT A MODULE DEPLOY. Issuance plus the six arming steps that take the forge from DEPLOYED
;; BUT INERT to operable. Until this lands, every forge door refuses with
;; "The VESTA forge is not configured -- A_SetVestaTokens must run first".
;;
;; ------------------------------------------------------------------------------------------
;; THE VESTA VERTICAL IS ALREADY BOOTED. CORRECTED 2026-12-01.
;; ------------------------------------------------------------------------------------------
;; This header used to open with "PREREQUISITE, AND IT IS NOT PART OF THIS ROUND: THE VESTA
;; VERTICAL MUST BE BOOTED", and claimed -- as a MEASUREMENT -- that native VESTA did not exist
;; and neither did the VestaMaker vault. Both claims were wrong, and both for the same reason:
;; the probes asked about ids that do not exist.
;;
;;   "VESTA-<any known suffix>"        native VESTA's ticker is VST, not VESTA. Its id is
;;                                     VST-8Nh-JO8JO4F5 -- name "Vesta", 24 decimals, konto
;;                                     EXOD, and all three special-state links already created.
;;   "VestaMakerVault-u-wSZ6mfnao2"    capital S for the digit 5. The real id is
;;                                     VestaMakerVault-u-w5Z6mfnao2, and there is a SECOND
;;                                     Vesta vault beside it, VestaMinerVault-u-w5Z6mfnao2.
;;
;; A `keys` scan of DPTF|PropertiesTable returns 22 tokens and of AQP-FVT.FVT|T returns 14 FVTs.
;; THAT is a measurement. Probing guessed ids with a live control is not -- a control proves the
;; probe can see SOMETHING, never that the id you asked about is the id that exists. Three
;; readers agreeing about a string that is not on chain is three readers agreeing about nothing.
;;
;; WHAT IT MEANT FOR THIS FILE: step 5 could only ever have failed. All three VST links are
;; already live on VST-8Nh-JO8JO4F5, and a Pact transaction is ATOMIC -- the first
;; C_CreateSleepingLink would have taken the three token issuances down with it. The links are
;; now each guarded by an existence test, which is what the REPL rehearsal always did.
;;
;; ------------------------------------------------------------------------------------------
;; WHY ONE TRANSACTION, AND NOT SIX
;; ------------------------------------------------------------------------------------------
;; A DPTF id embeds the first 12 characters of `prev-block-hash` (U|DALOS::UDC_Makeid), which
;; is BLOCK-level. So `(UDC_Makeid "PVESTA")` returns the id of the token issued in THIS block
;; and a DIFFERENT string in the next one. Splitting issuance from arming would mean either
;; hardcoding three ids nobody can know before sending, or re-deriving them in a later block
;; and getting three ids that do not exist. Issuing and consuming them in one transaction
;; removes the window entirely.
;;
;; NATIVE VESTA'S ID IS A LITERAL IN THE CODE BELOW, AND NOT A `read-msg`.
;;
;; It used to be `(read-msg "native-vesta-id")`, on the reasoning that the id depends on whatever
;; block the boot ran in and therefore could not be written at authoring time. The first half is
;; true and the conclusion does not follow: the boot ran MONTHS ago, so the id is simply a fact
;; to look up -- `VST-8Nh-JO8JO4F5`.
;;
;; NO `read-msg` IN A DEPLOY STEP. Owner ruling, 2026-12-01:
;;
;;   "we should try not to use such (read-msg ... constructors in deploy pipelines, it busts
;;    everything, since id need to add a payload to a specific step, and this isnt supported by
;;    the UI"
;;
;; A deploy UI sends a FILE. Attaching a distinct data payload to ONE numbered step of a
;; seventeen-step round is not something it offers, so a `read-msg` does not make a step
;; configurable -- it makes it UNSENDABLE. This one did, and the round was blocked on it.
;;
;; A wrong value still cannot slip through: `UEV_id` rejects an id that does not exist, and
;; A_SetVestaTokens rejects one whose decimals differ from the rest.
;;
;; DECIMALS ARE DERIVED, NOT WRITTEN. All three new tokens are issued at native VESTA's own
;; precision, read from chain. A_SetVestaTokens enforces that all four agree -- give Raw more
;; decimals than VESTA and UC_VestaForgeOutput's floor would silently truncate every forged
;; amount forever, conservatively, without ever failing anything.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT THE SIX ARMING STEPS ARE, AND WHY EACH IS LOAD-BEARING
;; ------------------------------------------------------------------------------------------
;; [2] THE CONDUIT GOVERNOR ROTATION IS THE ONE WITH NO ALTERNATIVE. Every door passes value
;;     through `DSP.VESTA-FORGE|CONDUIT` = DSP2, the Dispenser's SMART twin. It ships guarded
;;     by the dispenser KEYSET, which is right for the cronoton-driven minter -- the operator
;;     holds that key -- and FATAL for a user-driven door, because every forge would then need
;;     the operator's co-signature and no user could forge anything at all. Rotating the
;;     governor to a capability guard over `DSP|VESTA-FORGE-GOV` lets DSP authorise the account
;;     itself: `DALOS::UEV_SmartAccOwn` accepts a smart account's GOVERNOR as one of three
;;     ownership proofs. Same device as `S2-BUCKET|SC_NAME`. Found by
;;     `REPL/modules/VESTA-FORGE.repl`, which died on exactly that keyset the first time it
;;     reached C_MintVesta.
;; [3] ACCOUNT ROWS BEFORE ROLES -- a role cannot be set on an account with no row.
;; [4] THE ROLES ARE THE STEP WITH NO IN-CODE TRACE. `AQP|SC_NAME` mints and burns any token
;;     innately (DALOS::UR_AutonomicRoles lists it), which is why the COLLECT side needs no
;;     grant at all. No dispenser account is on that list. So the conduit needs a real BURN
;;     role on Raw and on Condensed and a real MINT role on native VESTA -- exactly those
;;     three, and nothing wider: the forge never mints its own input and never burns its own
;;     output. A missing grant surfaces inside a USER'S transaction as a DPTF role error
;;     naming a role nobody ever set.
;;     DSP1 also takes a MINT role on PRIMAL, for the minter/injector that follows this round.
;; [5] THE THREE VST LINKS. `VST|C>SLEEP` enforces `DPTF::UEV_Sleeping` on the token, so a
;;     missing link is not a degraded door -- it is a door that cannot open. IF A LINK ALREADY
;;     EXISTS (the boot may create them) that form aborts with its own message: delete that
;;     line and re-send the rest, same as a `create-table` that already exists.
;; [6] A_SetVestaTokens LAST, because every door dereferences that row in its first `let`
;;     binding. It enforces that all four ids exist, are DISTINCT, and share their precision.
;;
;; SIGNING -- three keys, and each is needed for a different call:
;;   EXOD (AncientHodler)   issues the three tokens and grants every role on them, including
;;                          the Primal MINT role to the standard dispenser account. It is also
;;                          the `patron` of every call here, so it pays: STOA for the three
;;                          issuances, IGNIS for the rest.
;;   the DISPENSER keyset   step 2 rotates a dispenser-owned account.
;;   native VESTA's konto   steps 3/4/5 touch native VESTA, and DPTF requires the TOKEN'S own
;;                          konto as executor for a role or a link. Expected to be EXOD again.
;;
;; WHY NOT THE GASLESS PATRON: see the note on the `patron` binding below. It cannot pay a
;; STOA fee from exec code, and this file would have died at the first token.
;;
;; Rehearsed end to end by `REPL/modules/VESTA-FORGE-ARMING.repl` (<<ARM-3>>..<<ARM-15>>),
;; which is the only thing in the tree that executes this file.
;;
;; AFTERWARDS, prove it rather than assume it -- all five must answer:
;;     (ouronet-ns.DSP.UR_VestaPrimalId)       ;; -> PVESTA-xxxxxxxxxxxx
;;     (ouronet-ns.DSP.UR_VestaRawId)          ;; -> RVESTA-xxxxxxxxxxxx
;;     (ouronet-ns.DSP.UR_VestaCondensedId)    ;; -> CVESTA-xxxxxxxxxxxx
;;     (ouronet-ns.DSP.UR_VestaNativeId)       ;; -> the id supplied above
;;     (ouronet-ns.DSP.URC_VestaMaxSleepYears "<some tier-7 account>")   ;; -> 25
;; ===========================================================================================

(namespace "ouronet-ns")

(let*
    (
        ;;EXOD (AncientHodler) ISSUES THE TOKENS AND GRANTS THE PERMISSIONS (owner,
        ;;2026-12-01). Written as a literal, which is this folder's convention for it --
        ;;every `Deploy/5_AqpBoot/*.pact` step carries the same string the same way, and the
        ;;tree has no constant for it.
        (exod:string
            "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
        ;;THE PATRON IS EXOD, NOT THE GASLESS SMART ACCOUNT, and that is a correction rather
        ;;than a choice. `DPTF|C_Issue` is STOA-priced, and the first draft of this file used
        ;;`(DALOS.GOV|DALOS|SC_NAME)` -- copied from PureV51, whose manual steps
        ;;are all IGNIS-priced or free. `REPL/modules/VESTA-FORGE-ARMING.repl` rehearsed it
        ;;and the fee transfer died:
        ;;  coin.pact:144  Capability not acquired:
        ;;                 CapabilityGuard {name: ouronet-ns.DALOS.DALOS|NATIVE-AUTOMATIC}
        ;;That patron's STOA account is a `c:` capability-guarded account, and
        ;;DALOS|NATIVE-AUTOMATIC cannot be acquired from exec code. A STOA-priced call needs a
        ;;patron whose STOA account is `k:`-guarded and signed for -- which EXOD's is, and
        ;;EXOD signs this transaction anyway. It would have failed on mainnet at the first
        ;;token, having deployed nothing.
        (patron:string exod)
        ;;THE ID IS A LITERAL, NOT A `read-msg`. This line used to be
        ;;`(read-msg "native-vesta-id")`, which made the step undeployable through the wallet:
        ;;a deploy UI sends a FILE, and attaching a different data payload to ONE numbered step
        ;;of a seventeen-step round is not something it offers. The id is knowable at authoring
        ;;time -- native VESTA is issued by the boot, long before this round -- so reading it
        ;;from a payload bought nothing and cost the only thing that mattered.
        ;;NO `read-msg` IN A DEPLOY STEP. Owner ruling, 2026-12-01.
        ;;Read from the chain 2026-12-01: name "Vesta", ticker VST, 24 decimals, konto EXOD.
        (native:string "VST-8Nh-JO8JO4F5")
        ;;NATIVE VESTA'S KONTO IS READ, NOT ASSUMED TO BE EXOD. EXOD owns the three tokens it
        ;;issues below, so it is the executor for every role on them. Native VESTA is issued
        ;;by the BOOT, in an earlier transaction, and both C_ToggleMintRole and the VST link
        ;;creators require the TOKEN'S OWN konto as executor -- so those four calls use
        ;;whoever the boot made the owner. In the expected case it is EXOD again; reading it
        ;;costs nothing and cannot be wrong.
        (vesta-owner:string (DPTF.UR_Konto native))
        (op:integer    (DPTF.UR_Decimals native))
        ;;NO PARENTHESES. `VESTA-FORGE|CONDUIT` is a `defconst`, not a `defun` -- so
        ;;`(DSP.VESTA-FORGE|CONDUIT)` applies a string as a function and the node
        ;;answers `Cannot apply value to a non-closure`. Its neighbours below are the
        ;;opposite: `GOV|DSP1|SC_NAME` and `GOV|DALOS|SC_NAME` really are `defun`s and must
        ;;keep their parens. The REPL rehearsal had this right -- `DSP.VESTA-FORGE|CONDUIT`
        ;;bare -- and the artefact did not, which is why a green suite did not catch it.
        (conduit:string DSP.VESTA-FORGE|CONDUIT)
        (dispenser:string (DSP.GOV|DSP1|SC_NAME))
        (bar:string (U|CT.CT_BAR))
    )
    ;;1]THE THREE TOKENS. can-add-special-role MUST be true on all three -- it is what lets
    ;;  step 4 grant the burn and mint roles the forge and the collect side run on.
    ;;  can-freeze / can-wipe stay FALSE: these are protocol tokens and nothing should be able
    ;;  to freeze a user's unforged Raw. Flags otherwise match native VESTA's own issuance.
    (TS01-C1.DPTF|C_Issue patron exod
        ["PrimalVesta" "RawVesta" "CondensedVesta"]
        ["PVESTA" "RVESTA" "CVESTA"]
        [op op op]
        [true true true]        ;; can-change-owner
        [true true true]        ;; can-upgrade
        [true true true]        ;; can-add-special-role
        [false false false]     ;; can-freeze
        [false false false]     ;; can-wipe
        [true true true])       ;; can-pause

    (let
        (
            ;;SAME BLOCK, SO SAME prev-block-hash, SO THESE ARE THE IDS JUST ISSUED. This is
            ;;the whole reason issuance and arming share a transaction.
            (primal:string    (U|DALOS.UDC_Makeid "PVESTA"))
            (raw:string       (U|DALOS.UDC_Makeid "RVESTA"))
            (condensed:string (U|DALOS.UDC_Makeid "CVESTA"))
        )
        ;;2]ARM THE CONDUIT. Without this, no user can open any door.
        (TS01-C1.DALOS|C_RotateGovernor patron conduit
            (create-capability-guard (DSP.DSP|VESTA-FORGE-GOV)))

        ;;3]ACCOUNT ROWS, before any role can be set on them.
        (map (lambda (t:string)
                 (TS01-A.DPTF|A_DeployAccount patron exod conduit t))
             [raw condensed])
        (TS01-A.DPTF|A_DeployAccount patron vesta-owner conduit native)
        (TS01-A.DPTF|A_DeployAccount patron exod dispenser primal)

        ;;4]THE ROLES. Exactly these four and nothing wider.
        ;;EXOD grants on the three tokens it just issued -- including the Primal MINT role
        ;;to the STANDARD dispenser account, which is what makes it the Primal minter and the
        ;;vault injector.
        (TS01-C1.DPTF|C_ToggleBurnRole patron exod conduit raw true)
        (TS01-C1.DPTF|C_ToggleBurnRole patron exod conduit condensed true)
        (TS01-C1.DPTF|C_ToggleMintRole patron exod dispenser primal true)
        ;;...and native VESTA's own konto grants on native VESTA.
        (TS01-C1.DPTF|C_ToggleMintRole patron vesta-owner conduit native true)

        ;;5]THE THREE SPECIAL-STATE LINKS ON NATIVE VESTA, EACH SKIPPED IF IT ALREADY EXISTS.
        ;;
        ;;  THIS USED TO READ "Drop any line that aborts with 'already exists' and re-send the
        ;;  rest", WHICH IS ADVICE THAT CANNOT BE TAKEN. A Pact transaction is ATOMIC: the first
        ;;  of these to abort takes the whole transaction with it, including the three token
        ;;  issuances above -- so there is never a partial result to resume from and never a
        ;;  "rest" to re-send. The operator's only move would have been to edit the file and
        ;;  send it all again, which is exactly what the sentence made sound unnecessary.
        ;;
        ;;  AND ALL THREE ARE ALREADY LIVE. Probed 2026-12-01 on VST-8Nh-JO8JO4F5, the native
        ;;  VESTA this round arms:
        ;;      UR_Sleeping -> Z|VST-8Nh-JO8JO4F5
        ;;      UR_Frozen   -> F|VST-8Nh-JO8JO4F5
        ;;      UR_Blessing -> B|VST-LBCiWgHD8zsl
        ;;  (`F|VST-...` and `B|VST-...` are both rows in DPTF|PropertiesTable, so this is a
        ;;  reading and not an empty-read artefact.) As written, this step could only ever fail.
        ;;
        ;;  THE GUARD IS COPIED FROM THE SUITE THAT REHEARSES THIS FILE.
        ;;  `REPL/modules/VESTA-FORGE-ARMING.repl` TX-ARM-01 already wrapped all three in exactly
        ;;  this `(if (= bar ...))` test -- so the FIXTURE was idempotent and the ARTEFACT was
        ;;  not, and a green rehearsal said nothing about the file it claims to rehearse. Same
        ;;  shape of gap as a test that asserts against a reconstruction instead of the bytes.
        (if (= bar (DPTF.UR_Sleeping native))
            (TS01-C2.VST|C_CreateSleepingLink patron vesta-owner native)
            "sleeping link already exists")
        (if (= bar (DPTF.UR_Frozen native))
            (TS01-C2.VST|C_CreateFrozenLink patron vesta-owner native)
            "frozen link already exists")
        (if (= bar (DPTF.UR_Blessing native))
            (TS01-C2.VST|C_CreateBlessedLink patron vesta-owner native)
            "blessed link already exists")

        ;;6]CONFIGURE THE FORGE. Last, and the only step that makes any door openable.
        (DSP.A_SetVestaTokens primal raw condensed native)
    )
)
