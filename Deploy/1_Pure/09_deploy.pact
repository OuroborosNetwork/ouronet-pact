;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 9 of 23
;; This is STEP 9 of 24 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-8 must have run first, including the init steps between deploys.
;; 4 source file(s), 678,572 gas measured in the REPL gas model, 344,943 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact
;;   2_CITIZEN/1_AOZ/01_AOZ+.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact
;;
;; TOTAL: 2 interface(s), 4 module(s), 22 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact
;;      interface  InfoOneV6
;;      module     INFO-ONE
;;   -- 2_CITIZEN/1_AOZ/01_AOZ+.pact
;;      module     AOZ
;;      table      AOZ|T|AssetCounter
;;      table      AOZ|T|PrimalTrueFungibles
;;      table      AOZ|T|PrimalOrtoFungibles
;;      table      AOZ|T|AutostakePairs
;;      table      AOZ|T|TrueFungibles
;;      table      AOZ|T|OrtoFungibles
;;      table      AOZ|T|SemiFungibles
;;      table      AOZ|T|NonFungibles
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact
;;      module     DPDC-UDC
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact
;;      interface  BrandingUsageTertiaryV4
;;      module     DPDC
;;      table      P|T
;;      table      P|MT
;;      table      DPSF|T|Properties
;;      table      DPSF|T|Nonces
;;      table      DPSF|T|VerumRoles
;;      table      DPSF|T|Account
;;      table      DPSF|T|AccountSupplies
;;      table      DPNF|T|Properties
;;      table      DPNF|T|Nonces
;;      table      DPNF|T|VerumRoles
;;      table      DPNF|T|Account
;;      table      DPNF|T|AccountSupplies
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact ==============
(interface InfoOneV6
    @doc "Exposes Functions from Information One Module"
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool))
    (defun INFO_DPTF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string))
    (defun INFO_DPTF|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer))
    (defun INFO_DPTF|Burn:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string amount:decimal))
    (defun INFO_DPTF|Control:object{OuronetInfoV4.ClientInfo} (patron:string id:string))
    (defun INFO_DPTF|DeployAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string))
    (defun INFO_DPTF|DonateFees:object{OuronetInfoV4.ClientInfo} (patron:string id:string))
    (defun INFO_DPTF|Issue:object{OuronetInfoV4.ClientInfo} (patron:string account:string name:[string]))
    (defun INFO_DPTF|Mint:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string amount:decimal origin:bool))
    (defun INFO_DPTF|ResetFeeTarget:object{OuronetInfoV4.ClientInfo} (patron:string id:string))
    (defun INFO_DPTF|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-owner:string))
    (defun INFO_DPTF|SetFee:object{OuronetInfoV4.ClientInfo} (patron:string id:string fee:decimal))
    (defun INFO_DPTF|SetFeeTarget:object{OuronetInfoV4.ClientInfo} (patron:string id:string target:string))
    (defun INFO_DPTF|SetMinMove:object{OuronetInfoV4.ClientInfo} (patron:string id:string min-move-value:decimal))
    (defun INFO_DPTF|ToggleFee:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool))
    (defun INFO_DPTF|ToggleFeeLock:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool fee-unlocks:integer))
    (defun INFO_DPTF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPTF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool))
    (defun INFO_DPTF|ToggleReservation:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool))
    (defun INFO_DPTF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPTF|Wipe:object{OuronetInfoV4.ClientInfo} (patron:string id:string atbw:string))
    (defun INFO_DPTF|WipeSlim:object{OuronetInfoV4.ClientInfo} (patron:string id:string atbw:string amtbw:decimal))
    (defun INFO_DPTF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPTF|ToggleMintRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPTF|ToggleFeeExemptionRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPTF|Transmute:object{OuronetInfoV4.ClientInfo} (patron:string id:string transmuter:string transmute-amount:decimal))
    (defun INFO_DPTF|ClearDispo:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DPTF|Transfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string sender:string receiver:string transfer-amount:decimal))
    (defun INFO_DPTF|MultiTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal]))
    (defun INFO_DPTF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal]))
    (defun INFO_DPTF|MultiBulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id-lst:[string] sender:string receiver-array:[[string]] transfer-amount-array:[[decimal]]))
    (defun INFO_DPOF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string))
    (defun INFO_DPOF|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer))
    (defun INFO_DPOF|AddQuantity:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonce:integer account:string amount:decimal))
    (defun INFO_DPOF|Burn:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonce:integer account:string amount:decimal))
    (defun INFO_DPOF|Control:object{OuronetInfoV4.ClientInfo} (patron:string id:string))
    (defun INFO_DPOF|DeployAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string))
    (defun INFO_DPOF|Issue:object{OuronetInfoV4.ClientInfo} (patron:string account:string name:[string]))
    (defun INFO_DPOF|Mint:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string amount:decimal))
    (defun INFO_DPOF|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-owner:string))
    (defun INFO_DPOF|MoveCreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string receiver:string))
    (defun INFO_DPOF|ToggleAddQuantityRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPOF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPOF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPOF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool))
    (defun INFO_DPOF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool))
    (defun INFO_DPOF|Transfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] sender:string receiver:string method:bool))
    (defun INFO_DPOF|Transmit:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] amounts:[decimal] sender:string receiver:string method:bool))
    (defun INFO_DPOF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces-array:[[integer]] sender:string receiver-lst:[string] method:bool))
    (defun INFO_DPOF|WipeSlim:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:decimal))
    (defun INFO_DPOF|WipePure:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun INFO_DPOF|WipeHeavy:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string))
    (defun INFO_DPOF|WipeClean:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonces:[integer]))
    (defun INFO_DPOF|WipeSlice:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces}))
    (defun INFO_DPOF|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string plan:object{DpofUdcV2.DPOF|WipeSlicePlan}))
    (defun INFO_VST|CreateFrozenLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string))
    (defun INFO_VST|CreateReservationLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string))
    (defun INFO_VST|CreateBlessedLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string))
    (defun INFO_VST|CreateVestingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string))
    (defun INFO_VST|CreateSleepingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string))
    (defun INFO_VST|CreateHibernatingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string))
    (defun INFO_VST|Freeze:object{OuronetInfoV4.ClientInfo} (patron:string freezer:string freeze-output:string dptf:string amount:decimal))
    (defun INFO_VST|RepurposeFrozen:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string))
    (defun INFO_VST|ToggleTransferRoleFrozenDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool))
    (defun INFO_VST|Reserve:object{OuronetInfoV4.ClientInfo} (patron:string reserver:string dptf:string amount:decimal))
    (defun INFO_VST|Unreserve:object{OuronetInfoV4.ClientInfo} (patron:string unreserver:string r-dptf:string amount:decimal))
    (defun INFO_VST|RepurposeReserved:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string))
    (defun INFO_VST|ToggleTransferRoleReservedDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool))
    (defun INFO_VST|Bless:object{OuronetInfoV4.ClientInfo} (patron:string blesser:string bless-output:string dptf:string amount:decimal))
    (defun INFO_VST|RepurposeBlessed:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string))
    (defun INFO_VST|Vest:object{OuronetInfoV4.ClientInfo} (patron:string vester:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer))
    (defun INFO_VST|Unvest:object{OuronetInfoV4.ClientInfo} (patron:string unvester:string dpof:string nonce:integer))
    (defun INFO_VST|RepurposeVested:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string))
    (defun INFO_VST|Sleep:object{OuronetInfoV4.ClientInfo} (patron:string sleeper:string target-account:string dptf:string amount:decimal seconds:integer))
    (defun INFO_VST|Unsleep:object{OuronetInfoV4.ClientInfo} (patron:string unsleeper:string dpof:string nonce:integer))
    (defun INFO_VST|Merge:object{OuronetInfoV4.ClientInfo} (patron:string merger:string dpof:string nonces:[integer]))
    (defun INFO_VST|RepurposeMerge:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string))
    (defun INFO_VST|RepurposeSleeping:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string))
    (defun INFO_VST|ToggleTransferRoleSleepingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool))
    (defun INFO_VST|Hibernate:object{OuronetInfoV4.ClientInfo} (patron:string hibernator:string target-account:string dptf:string amount:decimal dayz:integer))
    (defun INFO_VST|Awake:object{OuronetInfoV4.ClientInfo} (patron:string awaker:string dpof:string nonce:integer))
    (defun INFO_VST|Slumber:object{OuronetInfoV4.ClientInfo} (patron:string merger:string dpof:string nonces:[integer]))
    (defun INFO_VST|RepurposeSlumber:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string))
    (defun INFO_VST|RepurposeHibernating:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string))
    (defun INFO_VST|ToggleTransferRoleHibernatingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool))
    (defun INFO_ATS|Coil:object{OuronetInfoV4.ClientInfo} (patron:string coiler:string ats:string rt:string amount:decimal))
    (defun INFO_ATS|Constrict:object{OuronetInfoV4.ClientInfo} (patron:string constricter:string ats:string rt:string amount:decimal dayz:integer))
    (defun INFO_ATS|Curl:object{OuronetInfoV4.ClientInfo} (patron:string curler:string ats1:string ats2:string rt:string amount:decimal))
    (defun INFO_ATS|Brumate:object{OuronetInfoV4.ClientInfo} (patron:string brumator:string ats1:string ats2:string rt:string amount:decimal dayz:integer))
    (defun INFO_ATS|ColdRecovery:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string ats:string ra:decimal))
    (defun INFO_ATS|Cull:object{OuronetInfoV4.ClientInfo} (patron:string culler:string ats:string))
    (defun INFO_ATS|DirectRecovery:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string ats:string ra:decimal))
    (defun INFO_ATS|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string ats:string new-owner:string))
    (defun INFO_ATS|Control:object{OuronetInfoV4.ClientInfo} (patron:string ats:string can-change-owner:bool syphoning:bool hibernate:bool))
    (defun INFO_ATS|UpdateRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string ats:string royalty:decimal))
    (defun INFO_ATS|UpdateSyphon:object{OuronetInfoV4.ClientInfo} (patron:string ats:string syphon:decimal))
    (defun INFO_ATS|SetHibernationFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string peak:decimal decay:decimal))
    (defun INFO_ATS|ToggleParameterLock:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool))
    (defun INFO_ATS|AddSecondary:object{OuronetInfoV4.ClientInfo} (patron:string ats:string reward-token:string rt-nfr:bool))
    (defun INFO_ATS|ControlColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string c-nfr:bool c-fr:bool))
    (defun INFO_ATS|SetColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]]))
    (defun INFO_ATS|SetColdRecoveryDuration:object{OuronetInfoV4.ClientInfo} (patron:string ats:string soft-or-hard:bool base:integer growth:integer))
    (defun INFO_ATS|ToggleElite:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool))
    (defun INFO_ATS|ToggleUpgrade:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool))
    (defun INFO_ATS|SwitchColdRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool))
    (defun INFO_ATS|ControlHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string h-fr:bool))
    (defun INFO_ATS|SetHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal decay:integer))
    (defun INFO_ATS|SwitchHotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool))
    (defun INFO_ATS|SetDirectRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal))
    (defun INFO_ATS|SwitchDirectRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool))
    (defun INFO_ATS|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string))
    (defun INFO_ATS|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer))
    (defun INFO_ATS|Issue:object{OuronetInfoV4.ClientInfo} (patron:string account:string ats:[string]))
    (defun INFO_ATS|Fuel:object{OuronetInfoV4.ClientInfo} (patron:string fueler:string ats:string reward-token:string amount:decimal))
    (defun INFO_ATS|HotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string ats:string ra:decimal))
    (defun INFO_ATS|KickStart:object{OuronetInfoV4.ClientInfo} (patron:string kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal))
    (defun INFO_ATS|Redeem:object{OuronetInfoV4.ClientInfo} (patron:string redeemer:string id:string nonce:integer))
    (defun INFO_ATS|Reverse:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string id:string nonce:integer))
    (defun INFO_ATS|Syphon:object{OuronetInfoV4.ClientInfo} (patron:string syphon-target:string ats:string syphon-amounts:[decimal]))
    (defun INFO_ATS|WithdrawRoyalties:object{OuronetInfoV4.ClientInfo} (patron:string ats:string target:string))
    (defun INFO_ATS|VestedCoil:object{OuronetInfoV4.ClientInfo} (patron:string coiler-vester:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun INFO_ATS|VestedCurl:object{OuronetInfoV4.ClientInfo} (patron:string curler-vester:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer))
    (defun INFO_ATS|HOT-RBT|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string))
    (defun INFO_ATS|HOT-RBT|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer))
    (defun INFO_ATS|HOT-RBT|Repurpose:object{OuronetInfoV4.ClientInfo} (patron:string hot-rbt:string nonce:integer repurpose-to:string))
    (defun INFO_ATS|AddHotRBT:object{OuronetInfoV4.ClientInfo} (patron:string ats:string hot-rbt:string))
    (defun INFO_ATS|RemoveSecondary:object{OuronetInfoV4.ClientInfo} (patron:string remover:string ats:string reward-token:string))
    (defun INFO_SWP|ChangeOwnership:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-owner:string))
    (defun INFO_SWP|ModifyCanChangeOwner:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-boolean:bool))
    (defun INFO_SWP|ModifyWeights:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-weights:[decimal]))
    (defun INFO_SWP|ToggleAddLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string toggle:bool))
    (defun INFO_SWP|ToggleSwapCapability:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string toggle:bool))
    (defun INFO_SWP|EnableFrozenLP:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string))
    (defun INFO_SWP|EnableSleepingLP:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string))
    (defun INFO_SWP|UpdateAmplifier:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string amp:decimal))
    (defun INFO_SWP|UpdateFee:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-fee:decimal lp-or-special:bool))
    (defun INFO_SWP|UpdateSpecialFeeTargets:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string targets:[string]))
    (defun INFO_SWP|ToggleFeeLock:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string toggle:bool))
    (defun INFO_SWP|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string))
    (defun INFO_SWP|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer))
    (defun INFO_SWP|UpdatePendingBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer))
    (defun INFO_SWP|UpgradeBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer months:integer))
    (defun INFO_SWP|AddLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal))
    (defun INFO_SWP|AddStandardLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal))
    (defun INFO_SWP|AddIcedLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal))
    (defun INFO_SWP|AddGlacialLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal))
    (defun INFO_SWP|AddFrozenLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string frozen-dptf:string input-amount:decimal stoa-pid:decimal))
    (defun INFO_SWP|AddSleepingLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string sleeping-dpof:string nonce:integer stoa-pid:decimal))
    (defun INFO_SWP|RemoveLiquidity:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string lp-amount:decimal))
    (defun INFO_SWP|Fuel:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-amounts:[decimal]))
    (defun INFO_SWP|Firestarter:object{OuronetInfoV4.ClientInfo} (firestarter:string))
    (defun INFO_SWP|IssueStable:object{OuronetInfoV4.ClientInfo} (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool))
    (defun INFO_SWP|IssueStandard:object{OuronetInfoV4.ClientInfo} (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool))
    (defun INFO_SWP|IssueWeighted:object{OuronetInfoV4.ClientInfo} (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool))
    (defun INFO_SWP|IssueStablePool:object{OuronetInfoV4.ClientInfo} (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool))
    (defun INFO_SWP|IssueStandardPool:object{OuronetInfoV4.ClientInfo} (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool))
    (defun INFO_SWP|IssueWeightedPool:object{OuronetInfoV4.ClientInfo} (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool))
    (defun INFO_SWP|SingleSwapNoSlippage:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string))
    (defun INFO_SWP|SingleSwapWithSlippage:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun INFO_SWP|MultiSwapNoSlippage:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string))
    (defun INFO_SWP|MultiSwapWithSlippage:object{OuronetInfoV4.ClientInfo} (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun INFO_SWP|SmartSwapNoSlippage:object{OuronetInfoV4.ClientInfo} (patron:string account:string input-id:string input-amount:decimal output-id:string))
    (defun INFO_SWP|SmartSwapWithSlippage:object{OuronetInfoV4.ClientInfo} (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage}))
    (defun INFO_SWP|SmartSwapNoSlippageBundle:object{OuronetInfoV4.ClientInfo} (patron:string account:string input-id:string input-amount:decimal output-id:string bundle:object{SwapperUsageV4.SmartSwapPathBundle}))
    (defun INFO_SWP|SmartSwapWithSlippageBundle:object{OuronetInfoV4.ClientInfo} (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle}))
    (defun INFO_LIQUID|WrapStoa:object{OuronetInfoV4.ClientInfo} (patron:string wrapper:string amount:decimal))
    (defun INFO_LIQUID|WrapUnity:object{OuronetInfoV4.ClientInfo} (patron:string wrapper:string amount:decimal))
    (defun INFO_LIQUID|UnwrapUnity:object{OuronetInfoV4.ClientInfo} (patron:string unwrapper:string amount:decimal))
    (defun INFO_LIQUID|UnwrapStoa:object{OuronetInfoV4.ClientInfo} (patron:string unwrapper:string amount:decimal))
    (defun INFO_LIQUID|WrapUrStoa:object{OuronetInfoV4.ClientInfo} (patron:string wrapper:string amount:decimal))
    (defun INFO_LIQUID|UnwrapUrStoa:object{OuronetInfoV4.ClientInfo} (patron:string unwrapper:string amount:decimal))
    (defun INFO_ORBR|Compress:object{OuronetInfoV4.ClientInfo} (client:string ignis-amount:decimal))
    (defun INFO_ORBR|Sublimate:object{OuronetInfoV4.ClientInfo} (client:string target:string ouro-amount:decimal))
    (defun INFO_ORBR|SublimateV2:object{OuronetInfoV4.ClientInfo} (client:string target:string ouro-amount:decimal))
    (defun INFO_ORBR|WithdrawFees:object{OuronetInfoV4.ClientInfo} (patron:string id:string target:string))
    (defun INFO_DALOS|ControlSmartAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DALOS|DeploySmartAccount:object{OuronetInfoV4.ClientInfo} (account:string))
    (defun INFO_DALOS|DeployStandardAccount:object{OuronetInfoV4.ClientInfo} (account:string))
    (defun INFO_DALOS|RotateGovernor:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DALOS|RotateGuard:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DALOS|RotateStoa:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DALOS|RotateSovereign:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DALOS|UpdateEliteAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string))
    (defun INFO_DALOS|UpdateEliteAccountSquared:object{OuronetInfoV4.ClientInfo} (patron:string sender:string receiver:string))
    (defun UC_LiquidityTaxDeclaration:[string] (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}))
    (defun UC_TrimDecimalTrailingZeros:string (number:decimal))
)
(module INFO-ONE GOV
    @doc "INFO-ONE (InfoOneV2) is a read-only Stage-1 UI info module exposing INFO_ preview \
        \ functions that return ClientInfo objects (operation description, result text, \
        \ IGNIS/STOA cost estimates) for client operations across DALOS, DPTF, DPOF, VST, \
        \ ATS, SWP, LIQUID and ORBR. It re-derives costs purely via gas-price helpers and \
        \ each core module's URCi_ cost readers, with UC helpers for gas-price triggering \
        \ and output formatting; it performs no state writes."
    (implements InfoOneV6)
    (defconst GOV|MD_INFO|DPTF                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|INFO|DPTF_ADMIN)))
    (defcap GOV|INFO|DPTF_ADMIN ()                      (enforce-guard GOV|MD_INFO|DPTF))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|SWP|SC_NAME ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|SWP|SC_NAME)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst SWP|SC_NAME                               (GOV|SWP|SC_NAME))
    (defschema HibernatedNoncesView
        nonce:integer
        nonce-supply:decimal
        mint-time:time
        release-time:time
        hibernating-fee-promile:decimal
        remainder:decimal
        hibernating-fee:decimal
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool)
        (if trigger 0.0 full-price)
    )
    (defun UC_TrimDecimalTrailingZeros:string (number:decimal)
        @doc "Trims trailing zeros from a decimal number"
        (let* 
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (number-as-string:string (format "{}" [number]))
                (split-nas:[string] (ref-U|LST::UC_SplitString "." number-as-string))
                (integer-part:string (at 0 split-nas))
                (decimal-part:string (at 1 split-nas))
                (ldp:integer (length decimal-part))
                (trimmed-decimal-part:string
                    (fold
                        (lambda
                            (acc:string idx:integer)
                            (if (= (take -1 acc) "0")
                                (drop -1 acc)
                                acc
                            )    
                        )
                        decimal-part
                        (enumerate 0 (- ldp 1))
                    )
                )
                (resulted-string:string
                    (if (= trimmed-decimal-part "")
                        (+ integer-part ".0")
                        (concat [integer-part "." trimmed-decimal-part])
                    )
                )
            )
            resulted-string
        )
    )
    (defun UC_LiquidityTaxDeclaration:[string]
        (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData})
        @doc "The pre-text lines that DECLARE what an add-liquidity takes BEYOND its gas quote. \
            \ Adding liquidity charges the caller TWO different ways. Gas travels through the \
            \ OutputCumulator and lands in <ignis-need>, which every INFO_ already reports. The \
            \ Asymmetric-Liquidity TAX does not: it is IGNIS moved as PRINCIPAL (and LP \
            \ relinquished to the pool), so it never touches a cumulator and no ClientInfo field \
            \ saw it. Until 2026-09-14 that made the add-liquidity previews quote a number that \
            \ was correct and incomplete at the same time -- measured at modules/SWP.repl \
            \ <<SWP-I14>>, where 1118.83 was quoted and 1318.83 left the account. \
            \ The CLAD already computes both the figures and the per-leg wording; this only \
            \ presents them, which is why it is a UC_ over an argument and reads nothing. \
            \ NOTE the gaseous leg is NOT part of the tax total: it is billed as gas and is \
            \ therefore already inside <ignis-need>. Its text is carried for completeness."
        (let
            (
                (tax:decimal (at "total-ignis-tax-needed" clad))
                (relinquish:decimal (at "relinquish-lp" clad))
            )
            (+
                [
                    (if (> tax 0.0)
                        (format "PRINCIPAL, NOT included in the IGNIS cost below: {} IGNIS of Asymmetric-Liquidity TAX, transferred out of the account on top of the gas."
                            [tax])
                        "No Asymmetric-Liquidity TAX: this addition costs gas only."
                    )
                ]
                (+
                    (if (> relinquish 0.0)
                        [(format "PRINCIPAL, NOT included in the IGNIS cost below: {} LP relinquished to the pool."
                            [relinquish])]
                        []
                    )
                    [
                        (at "gaseous-text" clad)
                        (at "deficit-text" clad)
                        (at "special-text" clad)
                        (at "lqboost-text" clad)
                        (at "fueling-text" clad)
                    ]
                )
            )
        )
    )
    (defun INFO_DPTF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Update Pending Branding for {} DPTF" [entity-id])]
                [(format "Pending Branding for DPTF {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|UpgradeBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrade Branding for {} DPTF for {} month(s)" [entity-id months])]
                [(format "DPTF {} succesfully upgraded for {} months(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_UpgradeBranding months))
                []
            )
        )
    )
    (defun INFO_DPTF|Burn:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Burn {} {} on Account {}" [amount id sa])]
                [(format "Succesfully burned {} {} on Account {}" [amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Burn id account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPTF|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Control DPTF {} Boolean Properties" [id])]
                [(format "Succesfully controlled Properties of {}" [id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Control id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|DeployAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Deploys a new {} DPTF Account." [id])
                    (format "Deploys Token {} on the Ouronet Account {}" [id sa])
                ]
                [(format "DPTF {} added to {} Ouronet Account succesfully!" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_DeployAccount account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|DonateFees:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|DALOS|SC_NAME)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Donates {} collected Fees" [id])
                    (format "Collection Location: Ouronet Gas Station: {}" [sa])
                ]
                [(format "Fee Collection succesfully set to {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string name:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Issues {} DPTF(s)" [name])
                    (format "Also issues DPTF Accounts on {} Account" [sa])
                ]
                [(format "DPTF Issuance of {} succesfully completed" [name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DPTF::URCi_IssueGas (length name)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_IssueStoa (length name)))
                []
            )
        )
    )
    (defun INFO_DPTF|Mint:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal origin:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if origin
                        (format "Operation: Premine {} {} on Account {}" [amount id sa])
                        (format "Operation: Mint {} {} on Account {}" [amount id sa])
                    )
                ]
                [
                    (if origin
                        (format "Succesfully premined {} {} on Account {}" [amount id sa])
                        (format "Succesfully minted {} {} on Account {}" [amount id sa])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Mint id account origin)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPTF|ResetFeeTarget:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount (ref-DALOS::GOV|OUROBOROS|SC_NAME)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Resets Collection of Fees for {}" [id])
                    (format "Collection Location: Ouroboros Smart Ouronet Account {}" [sa])
                ]
                [(format "Fee Collection succesfully set to {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|RotateOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership for {} to {}" [id sa])]
                [(format "ID {} Ownership succesfully set to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_RotateOwnership id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPTF|SetFee:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string fee:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets fee for {} to {} Promille" [id fee])]
                [(format "Fee Promille succesfully set to {} Promille for {}" [fee id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFee id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [fee]
            )
        )
    )
    (defun INFO_DPTF|SetFeeTarget:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets fee target for {} to {} " [id sa])]
                [(format "Fee Target succesfully set for {} to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetFeeTarget id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [target]
            )
        )
    )
    (defun INFO_DPTF|SetMinMove:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string min-move-value:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets MinMove Value target for {} to {} " [id min-move-value])]
                [(format "MinMove Value succesfully set for {} to {}" [id min-move-value])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_SetMinMove id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [min-move-value]
            )
        )
    )
    (defun INFO_DPTF|ToggleFee:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Activates Fee Collection for {}" [id])
                        (format "Operation: Deactivates Fee Collection for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Fee Collection activated succesfully for {}" [id])
                        (format "Fee Collection deactivated succesfully for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFee id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFeeLock:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool fee-unlocks:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Locks Fee Settings for {}" [id])
                        (format "Operation: Unlocks Fee Collection for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Fee Settings succesfully locked for {}" [id])
                        (format "Fee Settings succesfully unlocked  for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFeeLock id toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPTF::URCi_ToggleFeeLockStoa id toggle))
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Freezes ID {} on Account" [id sa])
                        (format "Operation: Unfreezes ID {} on Account" [id sa])
                    )
                ]
                [
                    (if toggle
                        (format "Account {} succesfully frozen for {}" [sa id])
                        (format "Account {} succesfuly unfrozen for {}" [sa id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFreezeAccount id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|TogglePause:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Pauses ID {}" [id])
                        (format "Operation: Unpauses ID {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "ID {} succesfully pauses" [id])
                        (format "ID {} succesfully unpauses" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_TogglePause id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleReservation:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Opens Reservations for {}" [id])
                        (format "Operation: Closes Reservations for {}" [id])
                    )
                ]
                [
                    (if toggle
                        (format "Reservations succesfully opened for {}" [id])
                        (format "Reservations succesfully closed for {}" [id])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleReservation id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Adds Transfer Role for {} to {}" [id sa])
                        (format "Operation: Removes Transfer Role for {} to {}" [id sa])
                    )
                ]
                [
                    (if toggle
                        (format "Transfer Role succesfuly added for {} to {}" [id sa])
                        (format "Transfer Role succesfuly removed for {} to {}" [id sa])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleTransferRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|Wipe:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string atbw:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount atbw))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes all {} from account {}" [id sa])]
                [(format "Succesfully wiped all {} from account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_Wipe id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [atbw]
            )
        )
    )
    (defun INFO_DPTF|WipeSlim:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string atbw:string amtbw:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount atbw))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes {} {} from account {}" [amtbw id sa])]
                [(format "Succesfully wiped {} {} from account {}" [amtbw id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_WipeSlim id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [atbw amtbw]
            )
        )
    )
    (defun INFO_DPTF|Transfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string sender:string receiver:string transfer-amount:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (what-type:integer (at "type" (ref-TFT::URC_TransferClasses id sender receiver transfer-amount)))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_TransferCumulator what-type id sender receiver)
                )
                (receiver-amount:decimal (ref-TFT::URC_ReceiverAmount id sender receiver transfer-amount))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (dispo-check:bool (fold (and) true [(= id ea) (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Attempts to transfer {} {} from {} to {}" [transfer-amount id sa-s sa-r])
                        (format "This operation cannot execute for {} when {} {} Supply is Negative (current supply {})" [ea sa-s ouro sender-ouro-supply])
                        (format "In order to transfer {}, an {} supply of at least 0.0 is required." [ea ouro])
                    ]
                    [
                        (format "Operation: Transfers {} {} from {} to {}" [transfer-amount id sa-s sa-r])
                        (if (= receiver-amount transfer-amount)
                            (format "Receiver will receiver the full amount of {} {}" [transfer-amount id])
                            (format "Due to Fee Settings, Receiver will receive only {} {}" [receiver-amount id])
                        )
                    ]
                )
                [
                    (if (= receiver-amount transfer-amount)
                        (format "Succesfully transfered {} {} from {} to {}, moving the Full Amount to the Receiver" [transfer-amount id sa-s sa-r])
                        (format "Succesfully transfered {} {} from {} to {}, moving only {} to the Receiver due to DPTF Fee Settings" [transfer-amount id sa-s sa-r receiver-amount])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount receiver-amount)]
            )
        )
    )
    (defun INFO_DPTF|MultiTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id-lst:[string] sender:string receiver:string transfer-amount-lst:[decimal])
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiTransferCumulator id-lst sender receiver transfer-amount-lst)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (has-ea:bool (contains ea id-lst))
                (dispo-check:bool (fold (and) true [has-ea (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTFs as a Multi-Transfer" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Transfer cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, either remove {} from the list, or bring the {} Balance on {} to at least 0.0" [ea ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTFs as a Multi-Transfer" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Amounts are in their order: {}" [transfer-amount-lst])
                        (format "Movement occurs from {} to {}" [sa-s sa-r])
                    ]
                )
                [(format "Succesfully multi-transfered {} DPTFs from {} to {}" [(length id-lst) sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [id-lst transfer-amount-lst]
            )
        )
    )
    (defun INFO_DPTF|BulkTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string sender:string receiver-lst:[string] transfer-amount-lst:[decimal])
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_BulkTransferCumulator id sender receiver-lst transfer-amount-lst)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (dispo-check:bool (fold (and) true [(= id ea) (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTF in Bulk" [id])
                        (format "Operation cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, bring the {} Balance on {} to at least 0.0" [ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTF in Bulk" [id])
                        (format "Bulk Transfer means from one Sender, {} to multiple receivers" [sa-s])
                    ]
                )
                [(format "Succesfully bulk-transfered {} DPTF from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [receiver-lst transfer-amount-lst]
            )
        )
    )
    (defun INFO_DPTF|MultiBulkTransfer:object{OuronetInfoV4.ClientInfo}
        (patron:string id-lst:[string] sender:string receiver-array:[[string]] transfer-amount-array:[[decimal]])
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-TFT::URCi_MultiBulkTransferCumulator id-lst sender receiver-array transfer-amount-array)
                )
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (ea:string (ref-DALOS::UR_EliteAurynID))
                (ouro:string (ref-DALOS::UR_OuroborosID))
                (sender-ouro-supply:decimal (ref-DALOS::UR_TF_AccountSupply sender true))
                (has-ea:bool (contains ea id-lst))
                (dispo-check:bool (fold (and) true [has-ea (< sender-ouro-supply 0.0)]))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (if dispo-check
                    [
                        (format "Operation: Transfers {} DPTFs in MultiBulk at once" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "MultiBulkTransfer cannot execute, as moving {} requires at least 0.0 {} Balance on {}" [ea ouro sa-s])
                        (format "To proceed, either remove {} from the list, or bring the {} Balance on {} to at least 0.0" [ea ouro sa-s])
                    ]
                    [
                        (format "Operation: Transfers {} DPTFs in Bulk at once" [(length id-lst)])
                        (format "DPTFs are: {}" [id-lst])
                        (format "Transfer occurs from Sender, {} to multiple receivers, specific for each DPTF" [sa-s])
                        (format "Bulk Transfer DPTFs are {}" [id-lst])
                    ]
                )
                [(format "Succesfully multi-bulk-transfered {} DPTFs from Sender {} to {} Individual Receiver Lists" [(length id-lst) sa-s (length receiver-array)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [id-lst receiver-array transfer-amount-array]
            )
        )
    )
    (defun INFO_DPTF|ClearDispo:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-a:decimal (ref-DPTF::UR_AccountSupply ouro-id account))
                (ouro-amount:decimal (abs ouro-a))
            )
            (enforce (< ouro-a 0.0) "Dispo Clear requires Negative OURO")
            (let
                (
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
                    (auryndex-value:decimal (ref-ATS::URC_Index auryndex))
                    (elite-auryndex-value:decimal (ref-ATS::URC_Index elite-auryndex))
                    (a-prec:integer (ref-DPTF::UR_Decimals a-id))
                    (ea-prec:integer (ref-DPTF::UR_Decimals ea-id))
                    (burn-auryn-amount:decimal (floor (/ ouro-amount auryndex-value) a-prec))
                    (burn-elite-auryn-amount:decimal (floor (/ burn-auryn-amount elite-auryndex-value) ea-prec))
                    (total-ea:decimal (floor (* burn-elite-auryn-amount 2.5) ea-prec))
                    (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_ClearDispo account)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    [
                        (format "Operation: Clear the Negative Dispo of {} {} by leveraging EliteAuryn Supply" [ouro-amount ouro-id])
                        (format "{} {} is used to cover the Debt" [burn-elite-auryn-amount ea-id])
                        (format "{} {} is used as extra cost for the operation set to increase the {} Index" [(- total-ea burn-elite-auryn-amount) ea-id elite-auryndex])
                    ]
                    [(format "Succesfully cleared negative {} using {} {}" [ouro-id total-ea ea-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    []
                )
            )
        )
    )
    (defun INFO_DPTF|ClearDispoForeign:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string executee:string)
        @doc "Cost + narrative preview for TS01-C1's DPTF|C_ClearDispoForeign -- the DELEGATED \
            \ dispo clear, where <executor> settles <executee>'s negative OURO. \
            \ \
            \ The FIGURES are identical to INFO_DPTF|ClearDispo's, and deliberately so: both \
            \ Talos wrappers call the same TFT::C_ClearDispo, and the cost single-source \
            \ URCi_ClearDispo is keyed on the account being CLEARED. So this reader passes \
            \ <executee>, not <executor> -- passing the executor would price the wrong \
            \ account's debt, and since both are valid account ids it would price something \
            \ plausible rather than fail. Both are 51.0 IGNIS flat in the price table. \
            \ \
            \ What differs is the NARRATIVE: it names who executes, because that audit trail \
            \ is the only thing the foreign variant adds over the self variant."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (a-id:string (ref-DALOS::UR_AurynID))
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
                (ouro-a:decimal (ref-DPTF::UR_AccountSupply ouro-id executee))
                (ouro-amount:decimal (abs ouro-a))
            )
            (enforce (< ouro-a 0.0) "Dispo Clear requires Negative OURO")
            (let
                (
                    (auryndex:string (at 0 (ref-DPTF::UR_RewardToken ouro-id)))
                    (elite-auryndex:string (at 0 (ref-DPTF::UR_RewardToken a-id)))
                    (auryndex-value:decimal (ref-ATS::URC_Index auryndex))
                    (elite-auryndex-value:decimal (ref-ATS::URC_Index elite-auryndex))
                    (a-prec:integer (ref-DPTF::UR_Decimals a-id))
                    (ea-prec:integer (ref-DPTF::UR_Decimals ea-id))
                    (burn-auryn-amount:decimal (floor (/ ouro-amount auryndex-value) a-prec))
                    (burn-elite-auryn-amount:decimal (floor (/ burn-auryn-amount elite-auryndex-value) ea-prec))
                    (total-ea:decimal (floor (* burn-elite-auryn-amount 2.5) ea-prec))
                    (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_ClearDispo executee)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    [
                        (format "Operation: {} clears the Negative Dispo of {} {} held by {}, by leveraging that account's EliteAuryn Supply" [(ref-I|OURONET::OI|UC_ShortAccount executor) ouro-amount ouro-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
                        (format "{} {} is used to cover the Debt" [burn-elite-auryn-amount ea-id])
                        (format "{} {} is used as extra cost for the operation set to increase the {} Index" [(- total-ea burn-elite-auryn-amount) ea-id elite-auryndex])
                        "Both ownerships are enforced on execution: this force-spends the executee's EliteAuryn at 2.5x the debt, so it is not a favour the executor can do unilaterally"
                    ]
                    [(format "Succesfully cleared negative {} of {} using {} {}" [ouro-id (ref-I|OURONET::OI|UC_ShortAccount executee) total-ea ea-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    []
                )
            )
        )
    )
    (defun INFO_DPTF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Burn Role for {} to {}" [id sa]) (format "Operation: Removes Burn Role for {} to {}" [id sa]))]
                [(if toggle (format "Burn Role succesfuly added for {} to {}" [id sa]) (format "Burn Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleBurnRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleMintRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Mint Role for {} to {}" [id sa]) (format "Operation: Removes Mint Role for {} to {}" [id sa]))]
                [(if toggle (format "Mint Role succesfuly added for {} to {}" [id sa]) (format "Mint Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleMintRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|ToggleFeeExemptionRole:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Fee-Exemption Role for {} to {}" [id sa]) (format "Operation: Removes Fee-Exemption Role for {} to {}" [id sa]))]
                [(if toggle (format "Fee-Exemption Role succesfuly added for {} to {}" [id sa]) (format "Fee-Exemption Role succesfuly removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPTF::URCi_ToggleFeeExemptionRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPTF|Transmute:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string transmuter:string transmute-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount transmuter))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transmutes {} {} on Account {}" [transmute-amount id sa])]
                [(format "Succesfully transmuted {} {} on Account {}" [transmute-amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-TFT::URCi_Transmute id transmuter)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount transmute-amount)]
            )
        )
    )
    (defun INFO_DPOF|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Update Pending Branding for {} DPOF" [entity-id])]
                [(format "Pending Branding for DPOF {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|UpgradeBranding:object{OuronetInfoV4.ClientInfo}
        (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrade Branding for {} DPOF for {} month(s)" [entity-id months])]
                [(format "DPOF {} succesfully upgraded for {} months(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_UpgradeBranding months))
                []
            )
        )
    )
    (defun INFO_DPOF|AddQuantity:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string nonce:integer account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds {} to DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                [(format "Succesfully increased DPOF {} nonce {} quantity on Account {} by {}" [id nonce sa amount])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_AddQuantity id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|Burn:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string nonce:integer account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Burns {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                [(format "Succesfully burned {} Units of DPOF {} Nonce {} on Account {}" [amount id nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Burn id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls DPOF {} Boolean Properties" [id])]
                [(format "Succesfully controlled DPOF {} Boolean Properties" [id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Control id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|DeployAccount:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-DPOF::UEV_id id)
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Deploy a DPOF Account for DPOF {} on Ouronet Account {}" [id sa])]
                [(format "Succesfully deployed a New DPOF Account for DPOF {} on Ouronet Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_DeployAccount account)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string name:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Issues {} DPOF(s)" [name])
                    (format "Also issues DPTF Accounts on {} Account" [sa])
                ]
                [(format "DPOF Issuance of {} succesfully completed" [name])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DPOF::URCi_IssueGas (length name)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_IssueStoa (length name)))
                []
            )
        )
    )
    (defun INFO_DPOF|Mint:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string account:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_Mint id)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Mint {} {} on Account {}, on a new Nonce" [amount id sa])]
                [(format "Succesfully minted {} {} on Account {}, on a new Nonce" [amount id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_DPOF|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string id:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership for DPOF {} to {}" [id sa])]
                [(format "DPOF {} Ownership succesfully set to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_RotateOwnership id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|MoveCreateRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string receiver:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Moves the Create-Role of DPOF {} to {}" [id sa])]
                [(format "Create-Role of DPOF {} succesfully moved to {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCreateRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|ToggleAddQuantityRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Add-Quantity Role for {} to {}" [id sa]) (format "Operation: Removes Add-Quantity Role for {} to {}" [id sa]))]
                [(if toggle (format "Add-Quantity Role added for {} to {}" [id sa]) (format "Add-Quantity Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleAddQuantityRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleBurnRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Burn Role for {} to {}" [id sa]) (format "Operation: Removes Burn Role for {} to {}" [id sa]))]
                [(if toggle (format "Burn Role added for {} to {}" [id sa]) (format "Burn Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleBurnRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleFreezeAccount:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Freezes DPOF {} on Account {}" [id sa]) (format "Operation: Unfreezes DPOF {} on Account {}" [id sa]))]
                [(if toggle (format "Account {} succesfully frozen for {}" [sa id]) (format "Account {} succesfully unfrozen for {}" [sa id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleFreezeAccount id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|TogglePause:object{OuronetInfoV4.ClientInfo} (patron:string id:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Pauses DPOF {}" [id]) (format "Operation: Unpauses DPOF {}" [id]))]
                [(if toggle (format "DPOF {} succesfully paused" [id]) (format "DPOF {} succesfully unpaused" [id]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_TogglePause id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|ToggleTransferRole:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for {} to {}" [id sa]) (format "Operation: Removes Transfer Role for {} to {}" [id sa]))]
                [(if toggle (format "Transfer Role added for {} to {}" [id sa]) (format "Transfer Role removed for {} to {}" [id sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_ToggleTransferRole id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_DPOF|Transfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] sender:string receiver:string method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transfers DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                [(format "Succesfully transferred DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces]
            )
        )
    )
    (defun INFO_DPOF|Transmit:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces:[integer] amounts:[decimal] sender:string receiver:string method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa-r:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Transmits DPOF {} Nonces {} Amounts {} from {} to {}" [id nonces amounts sa-s sa-r])]
                [(format "Succesfully transmitted DPOF {} Nonces {} from {} to {}" [id nonces sa-s sa-r])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id nonces true)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces amounts]
            )
        )
    )
    (defun INFO_DPOF|BulkTransfer:object{OuronetInfoV4.ClientInfo} (patron:string id:string nonces-array:[[integer]] sender:string receiver-lst:[string] method:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa-s:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (all-nonces:[integer] (fold (+) [] nonces-array))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Bulk-transfers DPOF {} from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                [(format "Succesfully bulk-transferred DPOF {} from {} to {} Receivers" [id sa-s (length receiver-lst)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_MoveCumulator id all-nonces false)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [receiver-lst]
            )
        )
    )
    (defun INFO_DPOF|WipeSlim:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonce:integer amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wipes {} of DPOF {} Nonce {} from Account {}" [amount id nonce sa])]
                [(format "Succesfully wiped {} of DPOF {} Nonce {} from Account {}" [amount id nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeSlim id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount]
            )
        )
    )
    (defun INFO_DPOF|WipePure:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Pure-wipes DPOF {} on Account {} (pre-read removable nonces)" [id sa])]
                [(format "Succesfully pure-wiped DPOF {} on Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id removable-nonces-obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|WipeHeavy:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Heavy-wipes all viable DPOF {} Nonces from Account {}" [id sa])]
                [(format "Succesfully heavy-wiped DPOF {} from Account {}" [id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id (ref-DPOF::URHC_WipePure account id))))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DPOF|WipeClean:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Clean-wipes DPOF {} Nonces {} from Account {}" [id nonces sa])]
                [(format "Succesfully clean-wiped DPOF {} Nonces {} from Account {}" [id nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id (ref-DPOF::UDC_RemovableNonces nonces (ref-DPOF::UR_NoncesSupplies id nonces)))))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [nonces]
            )
        )
    )
    (defun INFO_DPOF|WipeSlice:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string removable-nonces-obj:object{DpofUdcV2.RemovableNonces})
        @doc "Hydra wipe SLICE preview: exact IGNIS cost of one <Cp_WipeSlice> tx, computed \
            \ from the slice's own payload via the same URCi the executor bills from."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (n:integer (length (at "r-nonces" removable-nonces-obj)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe slice of {} DPOF {} Nonce(s) from Account {}" [n id sa])]
                [(format "Succesfully sliced-wiped {} DPOF {} Nonce(s) from Account {}" [n id sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id removable-nonces-obj)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [n]
            )
        )
    )
    (defun INFO_DPOF|WipeFull:object{OuronetInfoV4.ClientInfo} (patron:string id:string account:string plan:object{DpofUdcV2.DPOF|WipeSlicePlan})
        @doc "Hydra wipe FULL preview: grand-total IGNIS across the whole <URHC_BuildWipeSlicePlan> \
            \ plan = the sum of every slice's own <INFO_DPOF|WipeSlice> cost (per-slice ifp sums \
            \ mirror the executor byte-for-byte)."
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (slices:[object{DpofUdcV2.RemovableNonces}] (at "slices" plan))
                (total-ifp:decimal
                    (fold (+) 0.0
                        (map
                            (lambda
                                (slice:object{DpofUdcV2.RemovableNonces})
                                (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_WipeCumulator id slice))
                            )
                            slices
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Hydra wipe campaign of DPOF {} on Account {} over {} slice tx(s)" [id sa (at "slice-count" plan)])]
                [(format "Succesfully hydra-wiped DPOF {} on Account {} in {} slice tx(s)" [id sa (at "slice-count" plan)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron total-ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(at "slice-count" plan)]
            )
        )
    )
    (defun INFO_VST|Hibernate:object{OuronetInfoV4.ClientInfo}
        (patron:string hibernator:string target-account:string dptf:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Hibernate hibernator target-account dptf amount dayz)))
                (sa-hibernator:string (ref-I|OURONET::OI|UC_ShortAccount hibernator))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Hibernates {} {} for {} Days" [amount dptf dayz])
                ]
                [
                    (format "Sucesfully hibernated {} {} on Account {} for a Duration of {} days." [amount dptf sa-hibernator dayz])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) dayz]
            )
        )
    )
    (defun INFO_VST|Awake:object{OuronetInfoV4.ClientInfo}
        (patron:string awaker:string dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-VST:module{VestingV5} VST)
                (dptf-id:string (ref-DPOF::UR_Hibernation dpof))
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time mint-time))
                (hibernating-fee-promile:decimal
                    (if (>= elapsed-time hibernating-period)
                        0.0
                        (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
                    )
                )
                (remainder:decimal
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Awake awaker dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Awakens {} Nonce {}, returning its underlying DPTF, {}." [dpof nonce dptf-id])
                    (format "The maximum awakening fee of 800‰ (promille) is currently at {}‰." [hibernating-fee-promile])
                    (if (= hibernating-fee 0.0)
                        (format "This will release {} DPTF Tokens, with no awakening fee." [remainder])  
                        (format "This will release {} DPTF Tokens, while witholding {} as awakening fee." [remainder hibernating-fee])
                    )
                ]
                [
                    (format "Succesfully awakend {} Nonce {} returning {} {}." [dpof nonce dptf-id remainder])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Slumber:object{OuronetInfoV4.ClientInfo}
        (patron:string merger:string dpof:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-VST:module{VestingV5} VST)
                (dptf:string (ref-DPOF::UR_Hibernation dpof))
                (sm:string (ref-I|OURONET::OI|UC_ShortAccount merger))
                (nonces-supplies:[decimal] (ref-DPOF::UR_NoncesSupplies dpof nonces))
                (how-many:decimal (dec (length nonces)))
                (stu:[decimal] (ref-VST::URC_SecondsToUnlock dpof nonces))
                (compute-merge-all:[decimal] (ref-VST::UC_MergeAll nonces-supplies stu))
                (free-amount:decimal (at 0 compute-merge-all))
                (locked-amount:decimal (at 1 compute-merge-all))
                (weigthed-locked-amount-in-seconds:integer (floor (at 2 compute-merge-all)))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof merger nonces 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Slumbers {} {} Nonces {}, merging and awakening then." [how-many dpof nonces])
                    (format "Awakening happens automatically for all nonces at {}% fee" [0.0])
                    (if (!= free-amount 0.0)
                        (format "Released Amount will be {}!" [free-amount])
                        "There will be no release amount, as none of the selected Nonces are ripe!"
                    )
                    (if (!= locked-amount 0.0)
                        (let
                            (
                                (ref-U|VST:module{UtilityVstV3} U|VST)
                                (release-date:time (at 0 (ref-U|VST::UC_MakeVestingDateList 0 weigthed-locked-amount-in-seconds 1)))
                            )
                            (format "An amount of {} due for release at {} still remains locked!" [locked-amount release-date])
                        )
                        "There will be no locked amount, as all selected Nonces are ripe!"
                    )
                ]
                [
                    (format "Succesfully merged Hibernated DPOF {} Nonces {} to Account {}" [dpof nonces sm])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|CreateFrozenLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Frozen Special-DPTF link for {}" [dptf])]
                [(format "Frozen Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateReservationLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Reservation Special-DPTF link for {}" [dptf])]
                [(format "Reservation Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateBlessedLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialTrueFungibleLink dptf)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Blessed Special-DPTF link for {}" [dptf])]
                [(format "Blessed Special-DPTF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialTrueFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateVestingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 1)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Vesting Special-DPOF link for {}" [dptf])]
                [(format "Vesting Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateSleepingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 2)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Sleeping Special-DPOF link for {}" [dptf])]
                [(format "Sleeping Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|CreateHibernatingLink:object{OuronetInfoV4.ClientInfo} (patron:string dptf:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_CreateSpecialOrtoFungibleLink dptf 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Creates the Hibernating Special-DPOF link for {}" [dptf])]
                [(format "Hibernating Special-DPOF link for {} created succesfully" [dptf])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-VST::URCi_CreateSpecialOrtoFungibleLinkStoa))
                []
            )
        )
    )
    (defun INFO_VST|Freeze:object{OuronetInfoV4.ClientInfo} (patron:string freezer:string freeze-output:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Freeze freezer freeze-output dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount freezer))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Freezes {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully froze {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeFrozen:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Frozen {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Frozen {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleFrozenDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleFrozenDPTF s-dptf)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Frozen {} to {}" [s-dptf sa]) (format "Operation: Removes Transfer Role for Frozen {} to {}" [s-dptf sa]))]
                [(if toggle (format "Transfer Role for Frozen {} added to {}" [s-dptf sa]) (format "Transfer Role for Frozen {} removed from {}" [s-dptf sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_VST|Reserve:object{OuronetInfoV4.ClientInfo} (patron:string reserver:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Reserve reserver dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount reserver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Reserves {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully reserved {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|Unreserve:object{OuronetInfoV4.ClientInfo} (patron:string unreserver:string r-dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unreserve unreserver r-dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount unreserver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unreserves {} {} on Account {}" [amount r-dptf sa])]
                [(format "Succesfully unreserved {} {} on Account {}" [amount r-dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeReserved:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Reserved {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Reserved {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleReservedDPTF:object{OuronetInfoV4.ClientInfo} (patron:string s-dptf:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleReservedDPTF s-dptf)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Reserved {} to {}" [s-dptf sa]) (format "Operation: Removes Transfer Role for Reserved {} to {}" [s-dptf sa]))]
                [(if toggle (format "Transfer Role for Reserved {} added to {}" [s-dptf sa]) (format "Transfer Role for Reserved {} removed from {}" [s-dptf sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_VST|Bless:object{OuronetInfoV4.ClientInfo} (patron:string blesser:string bless-output:string dptf:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Bless blesser bless-output dptf amount)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount blesser))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Blesses {} {} on Account {}" [amount dptf sa])]
                [(format "Succesfully blessed {} {} on Account {}" [amount dptf sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)]
            )
        )
    )
    (defun INFO_VST|RepurposeBlessed:object{OuronetInfoV4.ClientInfo} (patron:string dptf-to-repurpose:string repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeTrueFungible dptf-to-repurpose repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Blessed {} from {} to {}" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Blessed {} repurposed from {} to {} succesfully" [dptf-to-repurpose repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Vest:object{OuronetInfoV4.ClientInfo} (patron:string vester:string target-account:string dptf:string amount:decimal offset:integer seconds:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Vest vester target-account dptf amount offset seconds milestones)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Vests {} {} to {} across {} milestone(s)" [amount dptf sa milestones])]
                [(format "Succesfully vested {} {} to {} across {} milestone(s)" [amount dptf sa milestones])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) milestones]
            )
        )
    )
    (defun INFO_VST|Unvest:object{OuronetInfoV4.ClientInfo} (patron:string unvester:string dpof:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unvest unvester dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unvests {} Nonce {}, releasing its matured underlying DPTF" [dpof nonce])]
                [(format "Succesfully unvested {} Nonce {}" [dpof nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeVested:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Vested {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Vested {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Sleep:object{OuronetInfoV4.ClientInfo} (patron:string sleeper:string target-account:string dptf:string amount:decimal seconds:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Sleep sleeper target-account dptf amount seconds)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sleeps {} {} to {} for {} second(s)" [amount dptf sa seconds])]
                [(format "Succesfully slept {} {} to {} for {} second(s)" [amount dptf sa seconds])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount amount) seconds]
            )
        )
    )
    (defun INFO_VST|Unsleep:object{OuronetInfoV4.ClientInfo} (patron:string unsleeper:string dpof:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Unsleep unsleeper dpof nonce)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unsleeps {} Nonce {}, returning its underlying DPTF" [dpof nonce])]
                [(format "Succesfully unslept {} Nonce {}" [dpof nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|Merge:object{OuronetInfoV4.ClientInfo} (patron:string merger:string dpof:string nonces:[integer])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof merger nonces 2)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount merger))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Merges Sleeping {} Nonces {} on Account {}" [dpof nonces sa])]
                [(format "Succesfully merged Sleeping {} Nonces {} on Account {}" [dpof nonces sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeMerge:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof-to-repurpose repurpose-to nonces 2)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes-merges Sleeping {} Nonces {} from {} to {}" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Sleeping {} Nonces {} repurpose-merged from {} to {} succesfully" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeSleeping:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Sleeping {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Sleeping {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleSleepingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleSleepingDPOF s-dpof)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Sleeping {} to {}" [s-dpof sa]) (format "Operation: Removes Transfer Role for Sleeping {} to {}" [s-dpof sa]))]
                [(if toggle (format "Transfer Role for Sleeping {} added to {}" [s-dpof sa]) (format "Transfer Role for Sleeping {} removed from {}" [s-dpof sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_VST|RepurposeSlumber:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonces:[integer] repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_MergeNonces dpof-to-repurpose repurpose-to nonces 3)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes-slumbers Hibernating {} Nonces {} from {} to {}" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Hibernating {} Nonces {} repurpose-slumbered from {} to {} succesfully" [dpof-to-repurpose nonces repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|RepurposeHibernating:object{OuronetInfoV4.ClientInfo} (patron:string dpof-to-repurpose:string nonce:integer repurpose-from:string repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible dpof-to-repurpose nonce repurpose-from repurpose-to)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Hibernating {} Nonce {} from {} to {}" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                [(format "Hibernating {} Nonce {} repurposed from {} to {} succesfully" [dpof-to-repurpose nonce repurpose-from (ref-I|OURONET::OI|UC_ShortAccount repurpose-to)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_VST|ToggleTransferRoleHibernatingDPOF:object{OuronetInfoV4.ClientInfo} (patron:string s-dpof:string target:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_ToggleTransferRoleHibernatingDPOF s-dpof)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Adds Transfer Role for Hibernating {} to {}" [s-dpof sa]) (format "Operation: Removes Transfer Role for Hibernating {} to {}" [s-dpof sa]))]
                [(if toggle (format "Transfer Role for Hibernating {} added to {}" [s-dpof sa]) (format "Transfer Role for Hibernating {} removed from {}" [s-dpof sa]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun UDC_HibernatedNoncesView:object{HibernatedNoncesView}
        (n:integer a:decimal b:time c:time d:decimal e:decimal f:decimal)
        {"nonce"                    : n
        ,"nonce-supply"             : a
        ,"mint-time"                : b
        ,"release-time"             : c
        ,"hibernating-fee-promile"  : d
        ,"remainder"                : e
        ,"hibernating-fee"          : f}
    )
    (defun INFO_VST|HibernatedNoncesDisplay:[object{HibernatedNoncesView}]
        (account:string dpof:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (owned-nonces:[integer] (sort (ref-DPOF::URH_AccountNonces account dpof)))
                (l:integer (length owned-nonces))
            )
            (map
                (lambda
                    (idx:integer)
                    (INFO_VST|HibernatedNonceDisplay dpof (at idx owned-nonces))
                )
                (enumerate 0 (- l 1))
            )
        )
    )
    (defun INFO_VST|HibernatedNonceDisplay:object{HibernatedNoncesView}
        (dpof:string nonce:integer)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
                (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                (release-time:time (at "release-date" (at 0 meta-data-chain)))
                (hibernating-period:decimal (diff-time release-time mint-time))
                (present-time:time (at "block-time" (chain-data)))
                (elapsed-time:decimal (diff-time present-time mint-time))
                (hibernating-fee-promile:decimal
                    (if (>= elapsed-time hibernating-period)
                        0.0
                        (floor (- 800.0 (* 800.0 (/ elapsed-time hibernating-period))) 4)
                    )
                )
                (remainder:decimal 
                    (if (= hibernating-fee-promile 0.0)
                        nonce-supply
                        (at 0 (ref-U|ATS::UC_PromilleSplit hibernating-fee-promile nonce-supply precision))
                    )
                )
                (hibernating-fee:decimal (- nonce-supply remainder))
            )
            (UDC_HibernatedNoncesView
                nonce nonce-supply mint-time release-time hibernating-fee-promile remainder hibernating-fee
            )
        )
    )
    (defun INFO_ATS|Coil:object{OuronetInfoV4.ClientInfo}
        (patron:string coiler:string ats:string rt:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats rt amount)
                )
                (royalty-fee:decimal (at "royalty-fee" coil-data))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Coil coiler ats rt amount)))
                (sa-coiler:string (ref-I|OURONET::OI|UC_ShortAccount coiler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats])
                    (if (= royalty-fee 0.0)
                        (format "Deposit will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the Autostake Pool." [royalty-fee rt])
                    )
                    (format "Coil will generate {} {} as final output." [c-rbt-amount c-rbt])
                ]
                [
                    (format "Succesfully coiled {} {} on ATS-Pair {} generating {} {} on {} Account." [amount rt ats c-rbt-amount c-rbt sa-coiler])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount)]
            )
        )
    )
    (defun INFO_ATS|Constrict:object{OuronetInfoV4.ClientInfo}
        (patron:string constricter:string ats:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-VST:module{VestingV5} VST)
                (coil-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats rt amount dayz)
                )
                (royalty-fee:decimal (at "royalty-fee" coil-data))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (peak:decimal (ref-ATS::UR_PeakHibernatePromile ats))
                (decay:decimal (ref-ATS::UR_HibernateDecay ats))
                (v2:decimal (- peak (* (dec dayz) decay)))
                (fee-promile:decimal
                    (if (<= v2 0.0)
                        0.0
                        v2
                    )
                )
                (hibernate-entry-percent:string (format "{}%" [(/ fee-promile 10.0)]))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Constrict constricter ats rt amount dayz)))
                (sa-constricter:string (ref-I|OURONET::OI|UC_ShortAccount constricter))
                (ht:string (ref-DPTF::UR_Hibernation c-rbt))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats])
                    (if (= royalty-fee 0.0)
                        (format "Deposit will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the Autostake Pool." [royalty-fee rt])
                    )
                    (format "Constricting for {} Days will incurr a hibernation fee of {} on the Input {} after Royalty" [dayz hibernate-entry-percent c-rbt])
                    (format "Constricting will generate {} {} as final output." [c-rbt-amount ht])
                ]
                [
                    (format "Succesfully constricted {} {} on ATS-Pair {} generating {} {} on {} Account." [amount rt ats c-rbt-amount ht sa-constricter])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount)]
            )
        )
    )
    (defun INFO_ATS|Curl:object{OuronetInfoV4.ClientInfo}
        (patron:string curler:string ats1:string ats2:string rt:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats2 c-rbt1 c-rbt1-amount)
                )
                (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Curl curler ats1 ats2 rt amount)))
                (sa-curler:string (ref-I|OURONET::OI|UC_ShortAccount curler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats1])
                    (if (= royalty1-fee 0.0)
                        (format "Deposit in the first Autostake Pool will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the First Autostake Pool." [royalty1-fee rt])
                    )
                    (format "An Intermediary Output of {} {} will be generated" [c-rbt1-amount c-rbt1])
                    (format "The Output {} will then be further autostaked on the second ATS-Pair, the {}." [c-rbt1 ats2])
                    (if (= royalty2-fee 0.0)
                        (format "Deposit in the second Autostake Pool will be executed without any {} Royalty." [c-rbt1])
                        (format "{} {} will be retained as Royalty on the Second Autostake Pool." [royalty2-fee c-rbt1])
                    )
                    (format "Curl will generate {} {} as final output." [c-rbt2-amount c-rbt2])
                ]
                [
                    (format "Succesfully curled {} {} on ATS-Pairs {} and {} generating {} {} on {} Account." [amount rt ats1 ats2 c-rbt2-amount c-rbt2 sa-curler])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount)]
            )
        )
    )
    (defun INFO_ATS|Brumate:object{OuronetInfoV4.ClientInfo}
        (patron:string brumator:string ats1:string ats2:string rt:string amount:decimal dayz:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-VST:module{VestingV5} VST)
                (coil1-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmounts ats1 rt amount)
                )
                (royalty1-fee:decimal (at "royalty-fee" coil1-data))
                (c-rbt1:string (at "rbt-id" coil1-data))
                (c-rbt1-amount:decimal (at "rbt-amount" coil1-data))
                (coil2-data:object{AutostakeV4.CoilData}
                    (ref-ATS::URC_RewardBearingTokenAmountsWithHibernation ats2 c-rbt1 c-rbt1-amount dayz)
                )
                (royalty2-fee:decimal (at "royalty-fee" coil2-data))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (peak:decimal (ref-ATS::UR_PeakHibernatePromile ats2))
                (decay:decimal (ref-ATS::UR_HibernateDecay ats2))
                (v2:decimal (- peak (* (dec dayz) decay)))
                (fee-promile:decimal
                    (if (<= v2 0.0)
                        0.0
                        v2
                    )
                )
                (hibernate-entry-percent:string (format "{}%" [(/ fee-promile 10.0)]))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_Brumate brumator ats1 ats2 rt amount dayz)))
                (sa-brumator:string (ref-I|OURONET::OI|UC_ShortAccount brumator))
                (ht:string (ref-DPTF::UR_Hibernation c-rbt2))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Autostakes {} {} on the {} ATS-Pair." [amount rt ats1])
                    (if (= royalty1-fee 0.0)
                        (format "Deposit in the first Autostake Pool will be executed without any {} Royalty." [rt])
                        (format "{} {} will be retained as Royalty on the First Autostake Pool." [royalty1-fee rt])
                    )
                    (format "An Intermediary Output of {} {} will be generated" [c-rbt1-amount c-rbt1])
                    (format "The Output {} will then be further autostaked on the second ATS-Pair, the {}." [c-rbt1 ats2])
                    (if (= royalty2-fee 0.0)
                        (format "Deposit in the second Autostake Pool will be executed without any {} Royalty." [c-rbt1])
                        (format "{} {} will be retained as Royalty on the Second Autostake Pool." [royalty2-fee c-rbt1])
                    )
                    (format "Brumating for {} Days will incurr a hibernation fee of {} on the Input {} after Royalty" [dayz hibernate-entry-percent c-rbt1])
                    (format "Brumating will generate {} {} as final output." [c-rbt2-amount ht])
                ]
                [
                    (format "Succesfully brumated {} {} on ATS-Pairs {} and {} generating {} {} on {} Account." [amount rt ats1 ats2 c-rbt2-amount ht sa-brumator])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount)]
            )
        )
    )
    (defun INFO_ATS|ColdRecovery:object{OuronetInfoV4.ClientInfo}
        (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (index-name:string (ref-ATS::UR_IndexName ats))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (c-fr:bool (ref-ATS::UR_ColdRecoveryFeeRedirection ats))
                (elite:bool (ref-ATS::UR_EliteMode ats))
                (c-rbt-precision:integer (ref-DPTF::UR_Decimals c-rbt))
                (usable-cold-recovery-position:integer (ref-ATS::URC_WhichPosition ats ra recoverer))
                (fee-promile:decimal (ref-ATS::URCv_ColdRecoveryFee ats ra usable-cold-recovery-position))
                (c-rbt-fee-split:[decimal] (ref-U|ATS::UC_PromilleSplit fee-promile ra c-rbt-precision))
                (c-rbt-remainder:decimal (at 0 c-rbt-fee-split))
                (c-rbt-fee:decimal (at 1 c-rbt-fee-split))
                (major:integer (ref-DALOS::UR_Elite-Tier-Major recoverer))
                (minor:integer (ref-DALOS::UR_Elite-Tier-Minor recoverer))
                (position:integer
                    (if (= major 0)
                        0
                        (+ (* (- major 1) 7) minor)
                    )
                )
                (crd:[integer] (ref-ATS::UR_ColdRecoveryDuration ats))
                (h:integer (at position crd))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_ColdRecovery recoverer ats ra)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Places {} {} into Cold Recovery" [ra c-rbt])
                    (if (= usable-cold-recovery-position -1)
                        (format "You have {} Recovery Slots" [250])
                        (if elite
                            (format "You have up to {} Recovery Slots" [7])
                            (format "You have {} Recovery Slots" [7])
                        )
                    )
                    (if (!= c-rbt-fee 0.0)
                        (format "{}\n{}\n{}"
                            [
                                (format "Cold Recovery will incurr a Cold-Recovery-Fee of {}‰ (promile)" [fee-promile])
                                (if c-fr
                                    (format "This Fee is collected by strengthening the {}" [index-name])
                                    (format "This Fee is collected by burning the Reward Tokens {}" [rt-lst])
                                )
                                (format "And Amounts to {} {}" [(ref-ATS::URCv_RTSplitAmounts ats c-rbt-fee) rt-lst])
                            ]
                        )
                        (format "Cold Recovery will be executed {} Cold-Recovery-Fee" [0])
                    )
                    (format "{} {} will be recovarable after {} hour(s)" [(ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder) rt-lst h])
                ]
                [
                    (format "Succesfully placed {} {} ATS-Pair RBT into Cold Recovery" [ra ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount ra)]
            )
        )
    )
    (defun INFO_ATS|Cull:object{OuronetInfoV4.ClientInfo}
        (patron:string culler:string ats:string)
        (let
            (
                (ref-U|DEC:module{OuronetDecimalsV2} U|DEC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (c0:[decimal] (at "summed-culled-values" (ref-ATSU::URC_MultiCull ats culler)))
                (c1:[decimal] (ref-ATSU::URC_SingleCull ats culler 1))
                (c2:[decimal] (ref-ATSU::URC_SingleCull ats culler 2))
                (c3:[decimal] (ref-ATSU::URC_SingleCull ats culler 3))
                (c4:[decimal] (ref-ATSU::URC_SingleCull ats culler 4))
                (c5:[decimal] (ref-ATSU::URC_SingleCull ats culler 5))
                (c6:[decimal] (ref-ATSU::URC_SingleCull ats culler 6))
                (c7:[decimal] (ref-ATSU::URC_SingleCull ats culler 7))
                (ca:[[decimal]] [c0 c1 c2 c3 c4 c5 c6 c7])
                (cw:[decimal] (ref-U|DEC::UC_AddHybridArray ca))
                (rt-lst:[string] (ref-ATS::UR_RewardTokenList ats))
                (how-many-tokens:integer (length rt-lst))
                (empty:[decimal] (make-list how-many-tokens 0.0))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Cull culler ats)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    "Operation: Culls the Cold Recovery Positions, recovering RTs"
                    (if (= cw empty)
                        "Currently no RTs can be collected"
                        (format "Currently RTs {} can be recovered with amounts of: {}" [rt-lst cw])
                    )
                ]
                [
                    (format "Succesfully Culled {} RT(s) Tokens with amounts of {} from ATS-Pair {}" [how-many-tokens cw ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(map (ref-I|OURONET::OI|UC_FormatTokenAmount) cw)]
            )
        )
    )
    (defun INFO_ATS|DirectRecovery:object{OuronetInfoV4.ClientInfo}
        (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_DirectRecovery recoverer ats ra)))
                (c-rbt:string (ref-ATS::UR_ColdRewardBearingToken ats))
                (fee:decimal (ref-ATS::UR_DirectRecoveryFee ats))
                (c-rbt-remainder:decimal
                    (if (= fee 0.0)
                        ra
                        (at 0 (ref-U|ATS::UC_PromilleSplit fee ra (ref-DPTF::UR_Decimals c-rbt)))
                    )
                )
                (reward-tokens:[string] (ref-ATS::UR_RewardTokenList ats))
                (release-amounts:[decimal] (ref-ATS::URCv_RTSplitAmounts ats c-rbt-remainder))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Directly Recovers {} {}" [ra c-rbt])
                    (if (= fee 0.0)
                        "Direct Recovery will be executed without any Direct-Recovery Fee"
                        (format "Direct Recovery will be executed with {}‰ (promile) Direct Recovery Fee" [fee])
                    )
                    (format "Direct Recovery will yield {} {} Tokens" [release-amounts reward-tokens])
                ]
                [
                    (format "Succesfully recovered directly {} RBT Token on ATS-Pair" [ra ats])
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(map (ref-I|OURONET::OI|UC_FormatTokenAmount) release-amounts)]
            )
        )
    )
    (defun INFO_ATS|RotateOwnership:object{OuronetInfoV4.ClientInfo} (patron:string ats:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership of ATS-Pair {} to {}" [ats sa])]
                [(format "ATS-Pair {} Ownership succesfully set to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_RotateOwnership ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Control:object{OuronetInfoV4.ClientInfo} (patron:string ats:string can-change-owner:bool syphoning:bool hibernate:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Boolean Properties of ATS-Pair {}" [ats])]
                [(format "Succesfully controlled Properties of ATS-Pair {}" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_Control ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|UpdateRoyalty:object{OuronetInfoV4.ClientInfo} (patron:string ats:string royalty:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Royalty of ATS-Pair {} to {}" [ats royalty])]
                [(format "Royalty of ATS-Pair {} succesfully set to {}" [ats royalty])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdateRoyalty ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [royalty])
        ))
    (defun INFO_ATS|UpdateSyphon:object{OuronetInfoV4.ClientInfo} (patron:string ats:string syphon:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Syphon of ATS-Pair {} to {}" [ats syphon])]
                [(format "Syphon of ATS-Pair {} succesfully set to {}" [ats syphon])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdateSyphon ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [syphon])
        ))
    (defun INFO_ATS|SetHibernationFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string peak:decimal decay:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Hibernation Fees of ATS-Pair {} (peak {}, decay {})" [ats peak decay])]
                [(format "Hibernation Fees of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetHibernationFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [peak decay])
        ))
    (defun INFO_ATS|ToggleParameterLock:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Locks Parameters of ATS-Pair {}" [ats]) (format "Operation: Unlocks Parameters of ATS-Pair {}" [ats]))]
                [(if toggle (format "Parameters of ATS-Pair {} succesfully locked" [ats]) (format "Parameters of ATS-Pair {} succesfully unlocked" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleParameterLock ats toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_ToggleParameterLockStoa ats toggle)) [toggle])
        ))
    (defun INFO_ATS|AddSecondary:object{OuronetInfoV4.ClientInfo} (patron:string ats:string reward-token:string rt-nfr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds Secondary Reward-Token {} to ATS-Pair {}" [reward-token ats])]
                [(format "Secondary Reward-Token {} succesfully added to ATS-Pair {}" [reward-token ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_AddSecondary)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|ControlColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string c-nfr:bool c-fr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Cold-Recovery Fee flags of ATS-Pair {}" [ats])]
                [(format "Cold-Recovery Fee flags of ATS-Pair {} succesfully controlled" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ControlColdRecoveryFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetColdRecoveryFees:object{OuronetInfoV4.ClientInfo} (patron:string ats:string fee-positions:integer fee-thresholds:[decimal] fee-array:[[decimal]])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets the {} Cold-Recovery Fee positions of ATS-Pair {}" [fee-positions ats])]
                [(format "Cold-Recovery Fees of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetColdRecoveryFees)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetColdRecoveryDuration:object{OuronetInfoV4.ClientInfo} (patron:string ats:string soft-or-hard:bool base:integer growth:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Cold-Recovery Duration of ATS-Pair {} (base {}, growth {})" [ats base growth])]
                [(format "Cold-Recovery Duration of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetColdRecoveryDuration ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|ToggleElite:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Elite Mode on ATS-Pair {}" [ats]) (format "Operation: Disables Elite Mode on ATS-Pair {}" [ats]))]
                [(if toggle (format "Elite Mode enabled on ATS-Pair {}" [ats]) (format "Elite Mode disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleElite ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|ToggleUpgrade:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Upgradeability on ATS-Pair {}" [ats]) (format "Operation: Disables Upgradeability on ATS-Pair {}" [ats]))]
                [(if toggle (format "Upgradeability enabled on ATS-Pair {}" [ats]) (format "Upgradeability disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ToggleUpgrade ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|SwitchColdRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Cold-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Cold-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Cold-Recovery enabled on ATS-Pair {}" [ats]) (format "Cold-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchColdRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|ControlHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string h-fr:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Controls Hot-Recovery Fee flag of ATS-Pair {}" [ats])]
                [(format "Hot-Recovery Fee flag of ATS-Pair {} succesfully controlled" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_ControlHotRecoveryFee ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|SetHotRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal decay:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Hot-Recovery Fee of ATS-Pair {} ({}‰, decay {})" [ats promile decay])]
                [(format "Hot-Recovery Fee of ATS-Pair {} succesfully set" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetHotRecoveryFees ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [promile])
        ))
    (defun INFO_ATS|SwitchHotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Hot-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Hot-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Hot-Recovery enabled on ATS-Pair {}" [ats]) (format "Hot-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchHotRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|SetDirectRecoveryFee:object{OuronetInfoV4.ClientInfo} (patron:string ats:string promile:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sets Direct-Recovery Fee of ATS-Pair {} to {}‰" [ats promile])]
                [(format "Direct-Recovery Fee of ATS-Pair {} succesfully set to {}‰" [ats promile])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SetDirectRecoveryFee ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [promile])
        ))
    (defun INFO_ATS|SwitchDirectRecovery:object{OuronetInfoV4.ClientInfo} (patron:string ats:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Enables Direct-Recovery on ATS-Pair {}" [ats]) (format "Operation: Disables Direct-Recovery on ATS-Pair {}" [ats]))]
                [(if toggle (format "Direct-Recovery enabled on ATS-Pair {}" [ats]) (format "Direct-Recovery disabled on ATS-Pair {}" [ats]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_SwitchDirectRecovery ats)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [toggle])
        ))
    (defun INFO_ATS|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for ATS-Pair {}" [entity-id])]
                [(format "Pending Branding for ATS-Pair {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for ATS-Pair {} for {} month(s)" [entity-id months])]
                [(format "ATS-Pair {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_ATS|Issue:object{OuronetInfoV4.ClientInfo} (patron:string account:string ats:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues {} ATS-Pair(s) on Account {}" [(length ats) sa])]
                [(format "ATS-Pair Issuance of {} succesfully completed" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-ATS::URCi_IssueGas (length ats)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ATS::URCi_IssueStoa (length ats))) [])
        ))
    (defun INFO_ATS|Fuel:object{OuronetInfoV4.ClientInfo} (patron:string fueler:string ats:string reward-token:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount fueler))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Fuels {} {} into ATS-Pair {}" [amount reward-token ats])]
                [(format "Succesfully fueled {} {} into ATS-Pair {} from Account {}" [amount reward-token ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Fuel fueler ats reward-token amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount amount)])
        ))
    (defun INFO_ATS|HotRecovery:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string ats:string ra:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Places {} into Hot Recovery on ATS-Pair {}" [ra ats])]
                [(format "Succesfully placed {} into Hot Recovery on ATS-Pair {}" [ra ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_HotRecovery recoverer ats ra)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount ra)])
        ))
    (defun INFO_ATS|KickStart:object{OuronetInfoV4.ClientInfo} (patron:string kickstarter:string ats:string rt-amounts:[decimal] rbt-request-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: KickStarts ATS-Pair {} with RT amounts {} for {} RBT" [ats rt-amounts rbt-request-amount])]
                [(format "Succesfully kickstarted ATS-Pair {}" [ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_KickStart kickstarter ats rt-amounts rbt-request-amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount rbt-request-amount)])
        ))
    (defun INFO_ATS|Redeem:object{OuronetInfoV4.ClientInfo} (patron:string redeemer:string id:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Redeems {} Nonce {} on its ATS-Pair" [id nonce])]
                [(format "Succesfully redeemed {} Nonce {}" [id nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Redeem redeemer id nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Reverse:object{OuronetInfoV4.ClientInfo} (patron:string recoverer:string id:string nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Reverses (Recovers) {} Nonce {}" [id nonce])]
                [(format "Succesfully reversed {} Nonce {}" [id nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Recover recoverer id nonce)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|Syphon:object{OuronetInfoV4.ClientInfo} (patron:string syphon-target:string ats:string syphon-amounts:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount syphon-target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Syphons {} from ATS-Pair {} to {}" [syphon-amounts ats sa])]
                [(format "Succesfully syphoned from ATS-Pair {} to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_Syphon syphon-target ats syphon-amounts)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [syphon-amounts])
        ))
    (defun INFO_ATS|WithdrawRoyalties:object{OuronetInfoV4.ClientInfo} (patron:string ats:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws accrued Royalties of ATS-Pair {} to {}" [ats sa])]
                [(format "Succesfully withdrew Royalties of ATS-Pair {} to {}" [ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_WithdrawRoyalties ats target)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|VestedCoil:object{OuronetInfoV4.ClientInfo}
        (patron:string coiler-vester:string ats:string coil-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-VST:module{VestingV5} VST)
                (coil-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats coil-token amount))
                (c-rbt:string (at "rbt-id" coil-data))
                (c-rbt-amount:decimal (at "rbt-amount" coil-data))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (ref-ATSU::URCi_Coil coiler-vester ats coil-token amount)
                          (ref-VST::URCi_Vest coiler-vester target-account c-rbt c-rbt-amount offset duration milestones) ] []))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Coils {} {} on ATS-Pair {} and Vests the {} output to {} across {} milestone(s)" [amount coil-token ats c-rbt sa milestones])]
                [(format "Succesfully coiled and vested {} {} generating {} {} to {}" [amount coil-token c-rbt-amount c-rbt sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt-amount) milestones])
        ))
    (defun INFO_ATS|VestedCurl:object{OuronetInfoV4.ClientInfo}
        (patron:string curler-vester:string ats1:string ats2:string curl-token:string amount:decimal target-account:string offset:integer duration:integer milestones:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-VST:module{VestingV5} VST)
                (coil1-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats1 curl-token amount))
                (coil2-data:object{AutostakeV4.CoilData} (ref-ATS::URC_RewardBearingTokenAmounts ats2 (at "rbt-id" coil1-data) (at "rbt-amount" coil1-data)))
                (c-rbt2:string (at "rbt-id" coil2-data))
                (c-rbt2-amount:decimal (at "rbt-amount" coil2-data))
                (ico:object{IgnisCollectorV4.OutputCumulator}
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (ref-ATSU::URCi_Curl curler-vester ats1 ats2 curl-token amount)
                          (ref-VST::URCi_Vest curler-vester target-account c-rbt2 c-rbt2-amount offset duration milestones) ] []))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator ico))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount target-account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Curls {} {} across ATS-Pairs {} and {} and Vests the {} output to {} across {} milestone(s)" [amount curl-token ats1 ats2 c-rbt2 sa milestones])]
                [(format "Succesfully curled and vested {} {} generating {} {} to {}" [amount curl-token c-rbt2-amount c-rbt2 sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(ref-I|OURONET::OI|UC_FormatTokenAmount c-rbt2-amount) milestones])
        ))
    (defun INFO_ATS|HOT-RBT|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for Hot-RBT {}" [entity-id])]
                [(format "Pending Branding for Hot-RBT {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DPOF::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|HOT-RBT|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for Hot-RBT {} for {} month(s)" [entity-id months])]
                [(format "Hot-RBT {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-DPOF::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_ATS|HOT-RBT|Repurpose:object{OuronetInfoV4.ClientInfo} (patron:string hot-rbt:string nonce:integer repurpose-to:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
                (ref-VST:module{VestingV5} VST)
                (nonce-holder:string (ref-DPOF::UR_NonceHolder hot-rbt nonce))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount repurpose-to))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Repurposes Hot-RBT {} Nonce {} to {}" [hot-rbt nonce sa])]
                [(format "Hot-RBT {} Nonce {} succesfully repurposed to {}" [hot-rbt nonce sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VST::URCi_RepurposeOrtoFungible hot-rbt nonce nonce-holder repurpose-to)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|AddHotRBT:object{OuronetInfoV4.ClientInfo} (patron:string ats:string hot-rbt:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Adds Hot-RBT {} to ATS-Pair {}" [hot-rbt ats])]
                [(format "Hot-RBT {} succesfully added to ATS-Pair {}" [hot-rbt ats])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATS::URCi_AddHotRBT ats hot-rbt)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ATS|RemoveSecondary:object{OuronetInfoV4.ClientInfo} (patron:string remover:string ats:string reward-token:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount remover))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Removes Secondary Reward-Token {} from ATS-Pair {}" [reward-token ats])]
                [(format "Secondary Reward-Token {} succesfully removed from ATS-Pair {} (balance returned to {})" [reward-token ats sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ATSU::URCi_RemoveSecondary remover ats reward-token)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapUrStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} UrStoa to the Payment Key of the Unwrapper {}" [amount uw])]
                [(format "Succesfully unwrapped {} UrStoa to the Payment Key of the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapUrStoa unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapUrStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} UrStoa to the Payment Key of the Wrapper {}" [amount uw])]
                [(format "Succesfully wrapped {} UrStoa to the Payment Key of the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapUrStoa wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} Stoa to the Payment Key of the Unwrapper {}" [amount uw])]
                [(format "Succesfully unwrapped {} Stoa to the Payment Key of the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapStoa unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapStoa:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} Stoa to the Payment Key of the Wrapper {}" [amount uw])]
                [(format "Succesfully wrapped {} Stoa to the Payment Key of the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapStoa wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|WrapUnity:object{OuronetInfoV4.ClientInfo}
        (patron:string wrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount wrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Wraps {} native Unity into the Unity DPTF for the Wrapper {}" [amount uw])
                 "Wrapping is UNTAXED on both halves -- the native deposit bypasses the volumetric fee, so the DPTF you receive matches the Unity you gave exactly"]
                [(format "Succesfully wrapped {} native Unity for the Wrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_WrapUnity wrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_LIQUID|UnwrapUnity:object{OuronetInfoV4.ClientInfo}
        (patron:string unwrapper:string amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-LIQUID:module{StoaLiquidStakingV5} LIQUID)
                (uw:string (ref-I|OURONET::OI|UC_ShortAccount unwrapper))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Unwraps {} Unity DPTF back to native Unity for the Unwrapper {}" [amount uw])
                 "The REDEMPTION is untaxed -- it debits the backing directly rather than through a transfer, so no volumetric fee applies to the unwrap itself"
                 "The IGNIS figure below prices the DPTF transfer and burn. It does NOT include the token's volumetric fee, which is paid in Unity and not in IGNIS"]
                [(format "Succesfully unwrapped {} Unity DPTF for the Unwrapper {}" [amount uw])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-LIQUID::URCi_UnwrapUnity unwrapper amount)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_ORBR|Compress:object{OuronetInfoV4.ClientInfo}
        (client:string ignis-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (ignis-to-ouro:[decimal] (ref-ORBR::URCv_Compress ignis-amount))
                (ouro-remainder-amount:decimal (at 0 ignis-to-ouro))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Compresses {} Ignis GAS generating Ouroboros on {} with 98.5% efficiency; 1.5% is lost as Compression Fee" [ignis-amount sa])
                    "Only whole Ignis GAS Amounts greater than or equal to 1.0 can be used for Compression"
                    "Output depends on Ouroboros Price. A price of less than 1.00$ is treated as 1.00$ for Compression Math."
                ]
                [(format "Succesfully compressed {} Ignis GAS generating {} Ouroboros on {}" [ignis-amount ouro-remainder-amount sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|Sublimate:object{OuronetInfoV4.ClientInfo}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount target))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if (= client target)
                        (format "Operation: Sublimates {} Ouroboros from {} for self usage, generating IGNIS with 99.0% efficiency; 1.0% is lost as Sublimation Fee" [ouro-amount sa1])
                        (format "Operation: Sublimates {} Ouroboros from {}, generating IGNIS on {} with 99.0% efficiency; 1.0% is lost as Sublimation Fee." [ouro-amount sa1 sa2])
                    )
                    "Only Ouroboros Amounts greater than or equal to 1.0 can be used for Sublimation"
                    "Output depends on Ouroboros Price. A price of less than 1.00$ is treated as 1.00$ for Sublimation Math."
                ]
                [
                    (if (= client target)
                        (format "Succesfully sublimated {} Ouro for self usage, generating {} Ignis GAS on {}" [ouro-amount ignis-amount sa1])
                        (format "Succesfully sublimated {} Ouro from {} to {}, generating {} Ignis GAS" [ouro-amount sa1 sa2 ignis-amount])
                    )
                ]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|SublimateV2:object{OuronetInfoV4.ClientInfo}
        (client:string target:string ouro-amount:decimal)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount client))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount target))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ouro-remainder-amount:decimal (at 0 (ref-U|ATS::UC_PromilleSplit 10.0 ouro-amount (ref-DPTF::UR_Decimals ouro-id))))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Sublimates {} Ouroboros (positive-supply V2) from {} generating IGNIS on {} at 99.0% efficiency; 1.0% Sublimation Fee" [ouro-amount sa1 sa2])]
                [(format "Succesfully sublimated {} Ouro from {} to {}, generating {} Ignis GAS" [ouro-amount sa1 sa2 ignis-amount])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_ORBR|WithdrawFees:object{OuronetInfoV4.ClientInfo}
        (patron:string id:string target:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (st:string (ref-I|OURONET::OI|UC_ShortAccount target))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Withdraws collected standard-mode DPTF Fees of {} to {}" [id st])]
                [(format "Succesfully withdrew DPTF Fees for {} to Account {}" [id st])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ORBR::URCi_WithdrawFees id target)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ChangeOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-owner:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount new-owner))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Changes Ownership of SWP-Pair {} to {}" [swpair sa])]
                [(format "Succesfully changed ownership of SWP-Pair {} to {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ChangeOwnership swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ModifyCanChangeOwner:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-boolean:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Modifies <can-change-owner> of SWP-Pair {} to {}" [swpair new-boolean])]
                [(format "Succesfully updated <can-change-owner> of SWP-Pair {} to {}" [swpair new-boolean])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ModifyCanChangeOwner swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ModifyWeights:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string new-weights:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Modifies weights of SWP-Pair {} to {}" [swpair new-weights])]
                [(format "Succesfully updated SWP-Pair {} weights to {}" [swpair new-weights])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ModifyWeights swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|ToggleAddLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_ToggleAddLiquidity swpair toggle)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Enables adding liquidity for SWP-Pair {}" [swpair])
                        (format "Operation: Disables adding liquidity for SWP-Pair {}" [swpair])
                    )
                ]
                [
                    (if toggle
                        (format "Succesfully enabled adding liquidity for SWP-Pair {}" [swpair])
                        (format "Succesfully disabled adding liquidity for SWP-Pair {}" [swpair])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_SWP|ToggleSwapCapability:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_ToggleSwapCapability swpair toggle)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (if toggle
                        (format "Operation: Enables swapping for SWP-Pair {}" [swpair])
                        (format "Operation: Disables swapping for SWP-Pair {}" [swpair])
                    )
                ]
                [
                    (if toggle
                        (format "Succesfully enabled swapping for SWP-Pair {}" [swpair])
                        (format "Succesfully disabled swapping for SWP-Pair {}" [swpair])
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [toggle]
            )
        )
    )
    (defun INFO_SWP|EnableFrozenLP:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (current-frozen-link:string (ref-DPTF::UR_Frozen lp-id))
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp-issue:decimal (ref-DALOS::UR_UsagePrice "dptf"))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_EnableFrozenLP patron swpair)))
                (kfp:decimal
                    (if is-stoa-zero
                        0.0
                        (if (= current-frozen-link BAR)
                            kfp-issue 0.0
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Enables the Frozen LP Functionality for the SWP-Pair {} " [swpair])
                    (if (= current-frozen-link BAR)
                        (format "Also Issues a Frozen Link for the LP {}" [lp-id])
                        (format "Doesnt Issue a Frozen Link for the LP {} as it already exists with {}" 
                            [lp-id current-frozen-link]
                        )
                    )
                ]
                [
                    (if (= current-frozen-link BAR)
                        (format 
                            "Succesfully Issued Frozen LP and enabled Frozen LP Functionality on SWP-Pair {}" 
                            [swpair]
                        )
                        (format 
                            "Succesfully enabled Frozen LP Functionality on SWP-Pair {}, without issuing a Frozen LP, as it allready exists with id {}" 
                            [swpair current-frozen-link]
                        )
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron kfp)
                []
            )
        )
    )
    (defun INFO_SWP|EnableSleepingLP:object{OuronetInfoV4.ClientInfo}
        (patron:string swpair:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (current-sleeping-link:string (ref-DPTF::UR_Sleeping lp-id))
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp-issue:decimal (ref-DALOS::UR_UsagePrice "dpmf"))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_EnableSleepingLP patron swpair)))
                (kfp:decimal
                    (if is-stoa-zero
                        0.0
                        (if (= current-sleeping-link BAR)
                            kfp-issue 0.0
                        )
                    )
                )
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Enables the Sleeping LP Functionality for the SWP-Pair {} " [swpair])
                    (if (= current-sleeping-link BAR)
                        (format "Also Issues a Sleeping Link for the LP {}" [lp-id])
                        (format "Doesnt Issue a Sleeping Link for the LP {} as it already exists with {}" 
                            [lp-id current-sleeping-link]
                        )
                    )
                ]
                [
                    (if (= current-sleeping-link BAR)
                        (format 
                            "Succesfully Issued Sleeping LP and enabled Sleeping LP Functionality on SWP-Pair {}" 
                            [swpair]
                        )
                        (format 
                            "Succesfully enabled Sleeping LP Functionality on SWP-Pair {}, without issuing a Sleeping LP, as it allready exists with id {}" 
                            [swpair current-sleeping-link]
                        )
                    )
                ]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron kfp)
                []
            )
        )
    )
    (defun INFO_SWP|UpdateAmplifier:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string amp:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Amplifier of SWP-Pair {} to {}" [swpair amp])]
                [(format "Amplifier of SWP-Pair {} succesfully set to {}" [swpair amp])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateAmplifier swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [amp])
        ))
    (defun INFO_SWP|UpdateFee:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string new-fee:decimal lp-or-special:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates {} Fee of SWP-Pair {} to {}" [(if lp-or-special "LP" "Special") swpair new-fee])]
                [(format "Fee of SWP-Pair {} succesfully set to {}" [swpair new-fee])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateFee swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [new-fee])
        ))
    (defun INFO_SWP|UpdateSpecialFeeTargets:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string targets:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Special-Fee targets of SWP-Pair {} to {}" [swpair targets])]
                [(format "Special-Fee targets of SWP-Pair {} succesfully updated" [swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdateSpecialFeeTargets swpair)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [targets])
        ))
    (defun INFO_SWP|ToggleFeeLock:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string toggle:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(if toggle (format "Operation: Locks Fee Settings of SWP-Pair {}" [swpair]) (format "Operation: Unlocks Fee Settings of SWP-Pair {}" [swpair]))]
                [(if toggle (format "Fee Settings of SWP-Pair {} succesfully locked" [swpair]) (format "Fee Settings of SWP-Pair {} succesfully unlocked" [swpair]))]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_ToggleFeeLock swpair toggle)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWP::URCi_ToggleFeeLockStoa swpair toggle)) [toggle])
        ))
    (defun INFO_SWP|UpdatePendingBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending Branding for SWP-Pair {}" [entity-id])]
                [(format "Pending Branding for SWP-Pair {} updated succesfully" [entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWP::URCi_UpdatePendingBranding entity-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|UpgradeBranding:object{OuronetInfoV4.ClientInfo} (patron:string entity-id:string months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades Branding for SWP-Pair {} for {} month(s)" [entity-id months])]
                [(format "SWP-Pair {} succesfully upgraded for {} month(s)!" [entity-id months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWP::URCi_UpgradeBranding months)) [])
        ))
    (defun INFO_SWP|UpdatePendingBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Updates Pending LP-Branding for SWP-Pair {} entity-position {}" [swpair entity-pos])]
                [(format "Pending LP-Branding for SWP-Pair {} entity-position {} updated" [swpair entity-pos])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_UpdatePendingBrandingLPs swpair entity-pos)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|UpgradeBrandingLPs:object{OuronetInfoV4.ClientInfo} (patron:string swpair:string entity-pos:integer months:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Upgrades LP-Branding for SWP-Pair {} entity-position {} for {} month(s)" [swpair entity-pos months])]
                [(format "LP-Branding for SWP-Pair {} entity-position {} upgraded for {} month(s)!" [swpair entity-pos months])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SWPLC::URCi_UpgradeBrandingLPs months)) [])
        ))
    (defun INFO_SWP|Fuel:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_Fuel account swpair input-amounts true)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Fuels SWP-Pair {} " [swpair])
                    (format "Fueling with {} {} without issuing LP Tokens, increases LP Value" [input-amounts pool-tokens])
                    "WARNING: Spent tokens can never be recovered, permanently increasing LP Value"
                ]
                [(format "Succesfully fueled SWP-Pair {} with Token Amounts {}" [swpair input-amounts])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|Firestarter:object{OuronetInfoV4.ClientInfo}
        (firestarter:string)
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|SWP:module{UtilitySwpV3} U|SWP)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-ORBR:module{OuroborosV4} OUROBOROS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (input-ids:[string] [wstoa-id])
                (input-amounts:[decimal] [10.0])
                (output-id:string ouro-id)
                (swpair:string (ref-SWP::UR_PrimordialPool))
                (pool-type:string (ref-U|SWP::UC_PoolType swpair))
                (dsid:object{UtilitySwpV3.DirectSwapInputData}
                    (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id)
                )
                (fees:object{UtilitySwpV3.SwapFeez} (ref-SWPL::UDC_PoolFees swpair))
                (A:decimal (ref-SWP::UR_Amplifier swpair))
                (X:[decimal] (ref-SWP::UR_PoolTokenSupplies swpair))
                (X-prec:[integer] (ref-SWP::UR_PoolTokenPrecisions swpair))
                (input-positions:[integer] (ref-SWPI::URCv_PoolTokenPositions swpair input-ids))
                (output-position:integer (ref-SWP::URv_PoolTokenPosition swpair output-id))
                (W:[decimal] (ref-SWP::UR_Weigths swpair))
                (dtso:object{UtilitySwpV3.DirectTaxedSwapOutput}
                    (ref-SWPI::UC_BareboneSwapWithFeez firestarter pool-type dsid fees A X X-prec input-positions output-position W)
                )
                (gained-ouro:decimal (at "o-id-netto" dtso))
                (ouro-precision:integer (ref-DPTF::UR_Decimals ouro-id))
                (ouro-split:[decimal] (ref-U|ATS::UC_PromilleSplit 10.0 gained-ouro ouro-precision))
                (ouro-remainder-amount:decimal (at 0 ouro-split))
                (ignis-amount:decimal (ref-ORBR::URCv_Sublimate ouro-remainder-amount))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Uses 10 Native Stoa as Fuel to create Ignis GAS"]
                [(format "Succesfully used 10 Stoa to generate {} IGNIS with no IGNIS Costs" [ignis-amount])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_SWP|IssueStable:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Stable SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Stable SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueStandard:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Standard SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Standard SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueWeighted:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Weighted SWP-Pair with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Weighted SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_Issue account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron
                    (ref-SWPI::URCi_IssueStoa)) [])
        ))
    (defun INFO_SWP|IssueStablePool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal amp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Stable SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Stable SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|IssueStandardPool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Standard SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Standard SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|IssueWeightedPool:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string pool-tokens:[object{SwapperV5.PoolTokens}] fee-lp:decimal weights:[decimal] p:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Issues a Weighted SWP-Pair (multistep) with {} pool-tokens on Account {}" [(length pool-tokens) sa])]
                [(format "Weighted SWP-Pair issued succesfully on Account {}" [sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPI::URCi_IssuePool account pool-tokens)))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (+ (ref-DALOS::UR_UsagePrice "dptf") (ref-DALOS::UR_UsagePrice "swp"))) [])
        ))
    (defun INFO_SWP|SingleSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSlippageBounds swpair [input-id] [input-amount] output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Swaps {} {} to {} on SWP-Pair {} (no slippage protection)" [input-amount input-id output-id swpair])]
                [(format "Succesfully swapped {} {} to {} on SWP-Pair {}" [input-amount input-id output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair [input-id] [input-amount] output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SingleSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Swaps {} {} to {} on SWP-Pair {} (slippage {}%)" [input-amount input-id output-id swpair slippage])]
                [(format "Succesfully swapped {} {} to {} on SWP-Pair {}" [input-amount input-id output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair [input-id] [input-amount] output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|MultiSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSlippageBounds swpair input-ids input-amounts output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Multi-swaps {} to {} on SWP-Pair {} (no slippage protection)" [input-ids output-id swpair])]
                [(format "Succesfully multi-swapped {} to {} on SWP-Pair {}" [input-ids output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair input-ids input-amounts output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|MultiSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Multi-swaps {} to {} on SWP-Pair {} (slippage {}%)" [input-ids output-id swpair slippage])]
                [(format "Succesfully multi-swapped {} to {} on SWP-Pair {}" [input-ids output-id swpair])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_Swap account swpair input-ids input-amounts output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapNoSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_SpawnSmartSwapSlippageBounds input-id input-amount output-id -1.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} (auto-routed, no slippage protection)" [input-amount input-id output-id])]
                [(format "Succesfully smart-swapped {} {} to {}" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwap account input-id input-amount output-id -1.0 bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapWithSlippage:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} (auto-routed, slippage {}%)" [input-amount input-id output-id slippage])]
                [(format "Succesfully smart-swapped {} {} to {}" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwap account input-id input-amount output-id slippage slippage-bounds)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapNoSlippageBundle:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (bounds:object{SwapperUsageV4.Slippage} (ref-SWPU::UDC_Slippage 0.0 0 0.0))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} via a provided route bundle (no slippage protection)" [input-amount input-id output-id])]
                [(format "Succesfully smart-swapped {} {} to {} via bundle" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwapWithBundle account input-id input-amount output-id -1.0 bounds bundle)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|SmartSwapWithSlippageBundle:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string input-id:string input-amount:decimal output-id:string slippage-bounds:object{SwapperUsageV4.Slippage} bundle:object{SwapperUsageV4.SmartSwapPathBundle})
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPU:module{SwapperUsageV4} SWPU)
                (slippage:decimal (at "slippage-percent" slippage-bounds))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [(format "Operation: Smart-swaps {} {} to {} via a provided route bundle (slippage {}%)" [input-amount input-id output-id slippage])]
                [(format "Succesfully smart-swapped {} {} to {} via bundle" [input-amount input-id output-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPU::URCi_SmartSwapWithBundle account input-id input-amount output-id slippage slippage-bounds bundle)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [])
        ))
    (defun INFO_SWP|AddLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddStandardLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Standard (native-LP) Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Standard Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddStandardLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddStandardLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddStandardLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Standard (native-LP) Liquidity to SWP-Pair {} with amounts {} (multistep)" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Standard Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddStandardLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddIcedLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (enforce
                (ref-SWP::UR_IzFrozenLP swpair)
                (format "Frozen LP Functionality is not enabled on Swpair {}" [swpair])
            )
        )
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddIcedLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Iced Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Iced Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddIcedLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddGlacialLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string input-amounts:[decimal] stoa-pid:decimal)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (enforce
                (ref-SWP::UR_IzFrozenLP swpair)
                (format "Frozen LP Functionality is not enabled on Swpair {}" [swpair])
            )
        )
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddGlacialLiquidityClad account swpair input-amounts stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Glacial Liquidity to SWP-Pair {} with amounts {}" [swpair input-amounts])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Glacial Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddGlacialLiquidity account swpair input-amounts stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [input-amounts])
        ))
    (defun INFO_SWP|AddFrozenLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string frozen-dptf:string input-amount:decimal stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddFrozenLiquidityClad account swpair frozen-dptf input-amount stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Frozen Liquidity ({} {}) to SWP-Pair {}" [input-amount frozen-dptf swpair])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Frozen Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddFrozenLiquidity account swpair frozen-dptf input-amount stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [(ref-I|OURONET::OI|UC_FormatTokenAmount input-amount)])
        ))
    (defun INFO_SWP|AddSleepingLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string sleeping-dpof:string nonce:integer stoa-pid:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                (clad:object{SwapperLiquidityV4.CompleteLiquidityAdditionData}
                    (ref-SWPLC::URCi_AddSleepingLiquidityClad account swpair sleeping-dpof nonce stoa-pid))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                (+ [(format "Operation: Adds Sleeping Liquidity ({} Nonce {}) to SWP-Pair {}" [sleeping-dpof nonce swpair])]
                   (UC_LiquidityTaxDeclaration clad))
                [(format "Succesfully added Sleeping Liquidity to SWP-Pair {} from Account {}" [swpair sa])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_AddSleepingLiquidity account swpair sleeping-dpof nonce stoa-pid)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts) [nonce])
        ))
    (defun INFO_SWP|RemoveLiquidity:object{OuronetInfoV4.ClientInfo}
        (patron:string account:string swpair:string lp-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                (pool-token-ids:[string] (ref-SWP::UR_PoolTokens swpair))
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
                (pt-output-amounts:[decimal] (ref-SWPL::URC_LpBreakAmounts swpair lp-amount))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SWPLC::URCi_RemoveLiquidity account swpair lp-amount)))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                [
                    (format "Operation: Removes Liquidity on SWP-Pair {}" [swpair])
                    (format "Unfolding {} {} (LP-Tokens)." [lp-amount lp-id])
                    (format "This generates {} {}" [pt-output-amounts pool-token-ids])
                ]
                [(format "Removed {} LP Tokens from SWP-Pair {}, yielding {} of all Pool Tokens" [lp-amount swpair pt-output-amounts])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron ifp)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|ControlSmartAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_ControlSmartAccount account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Execute Smart Account Control."]
                [(format "Smart Ouronet Account {} controlled succesfully" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|DeploySmartAccount:object{OuronetInfoV4.ClientInfo} (account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp:decimal (ref-IGNIS::DALOS|URCi_DeploySmartAccount))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Deploy a Smart Ouronet Account."]
                [(format "Smart Ouronet Account {} deployed succesfully" [sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (if is-stoa-zero (ref-I|OURONET::OI|UDC_NoStoaCosts) (ref-I|OURONET::OI|UDC_FullStoaCosts kfp))
                []
            )
        )
    )
    (defun INFO_DALOS|DeployStandardAccount:object{OuronetInfoV4.ClientInfo} (account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-stoa-zero:bool (ref-IGNIS::URC_IsNativeGasZero))
                (kfp:decimal (ref-IGNIS::DALOS|URCi_DeployStandardAccount))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Deploy a Standard Ouronet Account."]
                [(format "Standard Ouronet Account {} deployed succesfully" [sa])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (if is-stoa-zero (ref-I|OURONET::OI|UDC_NoStoaCosts) (ref-I|OURONET::OI|UDC_FullStoaCosts kfp))
                []
            )
        )
    )
    (defun INFO_DALOS|RotateGovernor:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateGovernor account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Governor-Guard of an Ouronet Account."]
                [(format "Ouronet Account {} Governor-Guard rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateGuard:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateGuard account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Primary-Guard of an Ouronet Account."]
                [(format "Ouronet Account {} Primary-Guard rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateStoa:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateStoa account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Attached STOA-Address of an Ouronet Account."]
                [(format "Ouronet Account {} Attached Stoa-Address rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|RotateSovereign:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_RotateSovereign account)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Rotate the Sovereign of a Smart Ouronet Account."]
                [(format "Smart Ouronet Account {} Sovereign rotated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|UpdateEliteAccount:object{OuronetInfoV4.ClientInfo} (patron:string account:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_UpdateEliteAccount patron)))
                (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Update Elite Account Data for a single Ouronet Account"]
                [(format "Elite Account Data for {} updated succesfully!" [sa])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_DALOS|UpdateEliteAccountSquared:object{OuronetInfoV4.ClientInfo} (patron:string sender:string receiver:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (is-ignis-zero:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (ifp:decimal (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-IGNIS::DALOS|URCi_UpdateEliteAccountSquared patron)))
                (sa1:string (ref-I|OURONET::OI|UC_ShortAccount sender))
                (sa2:string (ref-I|OURONET::OI|UC_ShortAccount receiver))
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Update Elite Account Data for a two Ouronet Accounts"]
                [(format "Elite Account Data for {} and {} updated succesfully!" [sa1 sa2])]
                (if is-ignis-zero (ref-I|OURONET::OI|UDC_NoIgnisCosts) (ref-I|OURONET::OI|UDC_IgnisCosts patron ifp))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
)

;; ===== 2_CITIZEN/1_AOZ/01_AOZ+.pact ================================
;; AgeOfZalmoxis: already deployed and unchanged -- see LIVE_INTERFACES

(module AOZ GOV
    (implements AgeOfZalmoxis)
    (defconst GOV|MD_AOZ                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defconst GOV|SC_AOZ                                (keyset-ref-guard AOZ|SC_KEY))
    (defcap GOV ()                                      (compose-capability (GOV|AOZ_ADMIN)))
    (defcap GOV|AOZ_ADMIN ()
        (enforce-one
            "AOZ Admin not satisfed"
            [
                (enforce-guard GOV|MD_AOZ)
                (enforce-guard GOV|SC_AOZ)
            ]
        )
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst AOZ|SC_KEY                                (+ (CT_Namespace) ".us-0000_aozt-keyset"))
    (defconst AOZ|SC_NAME                               "Ѻ.ÅτhGźνΣhςвiàÁĘĚДÏWÉΨTěCÃŒnæi9цéŘQí¢лΞÛIчмfÓeżÜýЯàDÖ5αȚÞVđσγ₱0ęЬÔĄsĄLлKùvåH£ΞMFУûÊyđÜqdŽŚЖsĘъsПÂÔØŹÞŮγŚΣЧ6Ïж¢чPyòлБ14ÚęŃĄåîêтηΛbΦđkûÇĂζsБúĎdŸUЛзÙÂÚJηXťćж¥zщòÁŸRĘ")
    (defconst AOZ|SC_STOA-NAME                          "k:95a59029029524ebb250b2fafe6826ff88bb59c527d661cba3279d09a51d3bdf")
    (defconst AOZ|PBL                                   "9G.29k17uqiwBF7mbc3rzr5gz228lxepz7a0fwrja2Bgzk1czjCLja3wg9q1ey10ftFhxIAiFBHCtvotkmKIIxFisMni8EA6esncL3lg2uLLH2u89Er9sgbeGmK0k7b63xujf1nAIf5GB583fcE6pzFak2CwhEi1dHzI0F14tvtxv4H8r1ABk5weoJ7HfCoadMm1h8MjIwjzbDKo80H25AJL8I1JiFF66Iwjcj3sFrD9xaqz1ziEEBJICF2k81pG9ABpDk2rK4ooglCK3kmC0h7yvvakjIvMpGp00jnw2Cpg1HoxjK0HoqzuKciIIczGsEzCjoB43x7lKsxkzAm7op2urv0I85Kon7uIBmg328cuKMc8driw8boAFnrdqHEFhx4sFjm8DM44FutCykKGx7GGLnoeJLaC707lot9tM51krmp6KDG8Ii318fIc1L5iuzqEwDnkro35JthzlDD1GkJaGgze3kDApAckn3uMcBypdz4LxbDGrg5K2GdiFBdFHqdpHyssrH8t694BkBtM9EB3yI3ojbnrbKrEM8fMaHAH2zl4x5gdkHnpjAeo8nz")
    (defconst AOZ|COUNTER "AOZ-AssetCount")
    (defschema AOZ|AssetCounter
        primal-tfs:integer
        primal-ofs:integer
        atspairs:integer
        tfs:integer
        ofs:integer
        sfs:integer
        nfs:integer
    )
    (defschema AOZ|PrimalTrueFungibles
        primal-tf-id:string
    )
    (defschema AOZ|PrimalOrtoFungibles
        primal-of-id:string
    )
    (defschema AOZ|AutostakePairs
        atspair-id:string
    )
    (defschema AOZ|TrueFungibles
        tf-asset:string
    )
    (defschema AOZ|OrtoFungibles
        of-asset:string
    )
    (defschema AOZ|SemiFungibles
        sf-asset:string
    )
    (defschema AOZ|NonFungibles
        nf-asset:string
    )
    (deftable AOZ|T|AssetCounter:{AOZ|AssetCounter})                
    (deftable AOZ|T|PrimalTrueFungibles:{AOZ|PrimalTrueFungibles})  
    (deftable AOZ|T|PrimalOrtoFungibles:{AOZ|PrimalOrtoFungibles})  
    (deftable AOZ|T|AutostakePairs:{AOZ|AutostakePairs})            
    (deftable AOZ|T|TrueFungibles:{AOZ|TrueFungibles})              
    (deftable AOZ|T|OrtoFungibles:{AOZ|OrtoFungibles})              
    (deftable AOZ|T|SemiFungibles:{AOZ|SemiFungibles})              
    (deftable AOZ|T|NonFungibles:{AOZ|NonFungibles})                
    (defcap SECURE ()
        true
    )
    (defcap SECURE-ADMIN ()
        (compose-capability (SECURE))
        (compose-capability (GOV|AOZ_ADMIN))
    )
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun UC_Str:string (n:integer)
        (int-to-str 10 n)
    )
    (defun UR_CountPrimalTrueFungibles:integer ()
        (at "primal-tfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["primal-tfs"]))
    )
    (defun UR_CountPrimalOrtoFungibles:integer ()
        (at "primal-ofs" (read AOZ|T|AssetCounter AOZ|COUNTER ["primal-ofs"]))
    )
    (defun UR_CountATSPairs:integer ()
        (at "atspairs" (read AOZ|T|AssetCounter AOZ|COUNTER ["atspairs"]))
    )
    (defun UR_CountTrueFungibles:integer ()
        (at "tfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["tfs"]))
    )
    (defun UR_CountOrtoFungibles:integer ()
        (at "ofs" (read AOZ|T|AssetCounter AOZ|COUNTER ["ofs"]))
    )
    (defun UR_CountSemiFungibles:integer ()
        (at "sfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["sfs"]))
    )
    (defun UR_CountNonFungibles:integer ()
        (at "nfs" (read AOZ|T|AssetCounter AOZ|COUNTER ["nfs"]))
    )
    (defun UR_PrimalTrueFungible:string (position:integer)
        (at "primal-tf-id" (read AOZ|T|PrimalTrueFungibles (UC_Str position) ["primal-tf-id"]))
    )
    (defun UR_PrimalOrtoFungible:string (position:integer)
        (at "primal-of-id" (read AOZ|T|PrimalOrtoFungibles (UC_Str position) ["primal-of-id"]))
    )
    (defun UR_AutostakePair:string (position:integer)
        (at "atspair-id" (read AOZ|T|AutostakePairs (UC_Str position) ["atspair-id"]))
    )
    (defun UR_TrueFungible:string (position:integer)
        (at "tf-asset" (read AOZ|T|TrueFungibles (UC_Str position) ["tf-asset"]))
    )
    (defun UR_OrtoFungible:string (position:integer)
        (at "of-asset" (read AOZ|T|OrtoFungibles (UC_Str position) ["of-asset"]))
    )
    (defun UR_SemiFungible:string (position:integer)
        (at "sf-asset" (read AOZ|T|SemiFungibles (UC_Str position) ["sf-asset"]))
    )
    (defun UR_NonFungible:string (position:integer)
        @doc "FIXED 2026-09-14: this projected \"sf-asset\" -- the SemiFungible column, copy-pasted \
            \ from the reader directly above -- out of AOZ|T|NonFungibles, whose schema field is \
            \ <nf-asset> and whose writer XI_W|NonFungible writes <nf-asset>. A projecting `read` \
            \ does not reject an unknown column, it returns {}, so this died with \
            \ `Key \"sf-asset\" not found in object: {}` for EVERY position, always. The NonFungible \
            \ registry was therefore write-only through the public interface. It survived because \
            \ nothing in the suite called either half; pinned now by modules/AOZ.repl <<AOZ-06>>."
        (at "nf-asset" (read AOZ|T|NonFungibles (UC_Str position) ["nf-asset"]))
    )
    (defun XI_IncrementPrimalTrueFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "primal-tfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"primal-tfs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementPrimalOrtoFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "primal-ofs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"primal-ofs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementATSPairsCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "atspairs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"atspairs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementTrueFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "tfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"tfs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementOrtoFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "ofs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"ofs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementSemiFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "sfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"sfs" : (+ x 1)}
            )
        )
    )
    (defun XI_IncrementNonFungiblesCounter ()
        (require-capability (SECURE))
        (with-read AOZ|T|AssetCounter AOZ|COUNTER
            { "nfs" := x }
            (update AOZ|T|AssetCounter AOZ|COUNTER
                {"nfs" : (+ x 1)}
            )
        )
    )
    (defun XI_W|PrimalTrueFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|PrimalTrueFungibles (UC_Str position)
            {"primal-tf-id" : id}
        )
    )
    (defun XI_W|PrimalOrtoFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|PrimalOrtoFungibles (UC_Str position)
            {"primal-of-id" : id}
        )
    )
    (defun XI_W|AutostakePair (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|AutostakePairs (UC_Str position)
            {"atspair-id" : id}
        )
    )
    (defun XI_W|TrueFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|TrueFungibles (UC_Str position)
            {"tf-asset" : id}
        )
    )
    (defun XI_W|OrtoFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|OrtoFungibles (UC_Str position)
            {"of-asset" : id}
        )
    )
    (defun XI_W|SemiFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|SemiFungibles (UC_Str position)
            {"sf-asset" : id}
        )
    )
    (defun XI_W|NonFungible (id:string position:integer)
        (require-capability (SECURE))      
        (write AOZ|T|NonFungibles (UC_Str position)
            {"nf-asset" : id}
        )
    )
    (defun A_InitialiseCounters ()
        (with-capability (GOV|AOZ_ADMIN)
            (insert AOZ|T|AssetCounter AOZ|COUNTER
                {"primal-tfs"   : 0
                ,"primal-ofs"   : 0
                ,"atspairs"     : 0
                ,"tfs"          : 0
                ,"ofs"          : 0
                ,"sfs"          : 0
                ,"nfs"          : 0
                }
            )
        )
    )
    (defun A_RegisterPrimalTrueFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|PrimalTrueFungible id (+ (UR_CountPrimalTrueFungibles) 1))
            (XI_IncrementPrimalTrueFungiblesCounter)
        )
    )
    (defun A_RegisterPrimalOrtoFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|PrimalOrtoFungible id (+ (UR_CountPrimalOrtoFungibles) 1))
            (XI_IncrementPrimalOrtoFungiblesCounter)
        )
    )
    (defun A_RegisterAutostakePair (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|AutostakePair id (+ (UR_CountATSPairs) 1))
            (XI_IncrementATSPairsCounter)
        )
    )
    (defun A_RegisterTrueFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|TrueFungible id (+ (UR_CountTrueFungibles) 1))
            (XI_IncrementTrueFungiblesCounter)
        )
    )
    (defun A_RegisterOrtoFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|OrtoFungible id (+ (UR_CountOrtoFungibles) 1))
            (XI_IncrementOrtoFungiblesCounter)
        )
    )
    (defun A_RegisterSemiFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|SemiFungible id (+ (UR_CountSemiFungibles) 1))
            (XI_IncrementSemiFungiblesCounter)
        )
    )
    (defun A_RegisterNonFungible (id:string)
        (with-capability (SECURE-ADMIN)
            (XI_W|NonFungible id (+ (UR_CountNonFungibles) 1))
            (XI_IncrementNonFungiblesCounter)
        )
    )
    (defun C_SetupKosonicATS (index-name:string hot-rbt:string decay:integer)
        (let
            (
                (ref-TS01-C2:module{TalosStageOne_ClientTwoV6} TS01-C2)
                (patron:string AOZ|SC_NAME)
                (EsothericKosonID:string (UR_PrimalTrueFungible 2))
                (AncientKosonID:string (UR_PrimalTrueFungible 3))
            )
            (ref-TS01-C2::ATS|C_AddSecondary patron (ATS.UR_OwnerKonto index-name) index-name EsothericKosonID false)
            (ref-TS01-C2::ATS|C_AddSecondary patron (ATS.UR_OwnerKonto index-name) index-name AncientKosonID false)
            (ref-TS01-C2::ATS|C_AddHotRBT patron (ATS.UR_OwnerKonto index-name) index-name hot-rbt)
            (if (!= decay 0)
                (ref-TS01-C2::ATS|C_SetHotRecoveryFee patron (ATS.UR_OwnerKonto index-name) index-name 900.0 decay)
                true
            )
            (ref-TS01-C2::ATS|C_SwitchHotRecovery patron (ATS.UR_OwnerKonto index-name) index-name true)
        )
    )
)

;; --- tables for 01_AOZ+.pact (8 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table AOZ|T|AssetCounter)
;; (create-table AOZ|T|PrimalTrueFungibles)
;; (create-table AOZ|T|PrimalOrtoFungibles)
;; (create-table AOZ|T|AutostakePairs)
;; (create-table AOZ|T|TrueFungibles)
;; (create-table AOZ|T|OrtoFungibles)
;; (create-table AOZ|T|SemiFungibles)
;; (create-table AOZ|T|NonFungibles)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact ========
;; DpdcUdcV2: already deployed and unchanged -- see LIVE_INTERFACES

(module DPDC-UDC GOV
    @doc "DPDC-UDC is the data-construction module for the DPDC collectables family, \
        \ implementing DpdcUdcV2 and OuronetPolicyV2. It defines the core collectables \
        \ schemas (Properties, NonceElement/NonceData, VerumRoles, per-account roles, \
        \ AccountSupply, Set definitions, URI type/data, metadata) and exposes named UDC_ \
        \ constructors for each — including zero/default builders. It holds no domain tables \
        \ (only its policy tables), serving purely as the shared object-builder layer other \
        \ DPDC modules call."
    (implements OuronetPolicyV2)
    (implements DpdcUdcV2)
    (defconst GOV|MD_DPDC-UDC                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC-UDC_ADMIN)))
    (defcap GOV|DPDC-UDC_ADMIN ()                       (enforce-guard GOV|MD_DPDC-UDC))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC-UDC|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC-UDC|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|DPDC-UDC_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC-UDC_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DPDC-UDC_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|DPDC-UDC_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (mg:guard (create-capability-guard (P|DPDC-UDC|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UDC_DPDC|Properties:object{DpdcUdcV2.DPDC|Properties}
        (
            a:string b:string c:string d:string e:string
            f:bool g:bool h:bool i:bool
            j:bool k:bool l:bool m:bool
            n:bool o:integer p:integer
        )
        {"id"                           : a
        ,"owner-konto"                  : b
        ,"creator-konto"                : c
        ,"name"                         : d
        ,"ticker"                       : e
        ,"can-upgrade"                  : f
        ,"can-change-owner"             : g
        ,"can-change-creator"           : h
        ,"can-add-special-role"         : i
        ,"can-transfer-nft-create-role" : j
        ,"can-freeze"                   : k
        ,"can-wipe"                     : l
        ,"can-pause"                    : m
        ,"is-paused"                    : n
        ,"nonces-used"                  : o
        ,"set-classes-used"             : p}
    )
    (defun UDC_NonceElement:object{DpdcUdcV2.DPDC|NonceElement} 
        (   
            a:integer b:integer c:integer d:string
            e:object{DpdcUdcV2.DPDC|NonceData}
            f:object{DpdcUdcV2.DPDC|NonceData}
        )
        {"nonce-class"      : a
        ,"nonce-value"      : b
        ,"nonce-supply"     : c
        ,"nonce-holder"     : d
        ,"nonce-data"       : e
        ,"split-data"       : f}
    )
    (defun UDC_NonceData:object{DpdcUdcV2.DPDC|NonceData} 
        (
            a:decimal b:decimal c:string d:string 
            e:object{DpdcUdcV2.NonceMetaData}
            f:object{DpdcUdcV2.URI|Type}
            g:object{DpdcUdcV2.URI|Data}
            h:object{DpdcUdcV2.URI|Data}
            i:object{DpdcUdcV2.URI|Data}
        )
        {"royalty"          : a
        ,"ignis"            : b
        ,"name"             : c
        ,"description"      : d
        ,"meta-data"        : e
        ,"asset-type"       : f
        ,"uri-primary"      : g
        ,"uri-secondary"    : h
        ,"uri-tertiary"     : i}
    )
    (defun UDC_NonceMetaData:object{DpdcUdcV2.NonceMetaData}
        (a:decimal b:[integer] c:object)
        {"score"            : a
        ,"composition"      : b
        ,"meta-data"        : c}
    )
    (defun UDC_URI|Type:object{DpdcUdcV2.URI|Type}
        (a:bool b:bool c:bool d:bool e:bool f:bool g:bool)
        {"image"            : a
        ,"audio"            : b
        ,"video"            : c
        ,"document"         : d
        ,"archive"          : e
        ,"model"            : f
        ,"exotic"           : g}
    )
    (defun UDC_URI|Data:object{DpdcUdcV2.URI|Data}
        (a:string b:string c:string d:string e:string f:string g:string)
        {"image"            : a
        ,"audio"            : b
        ,"video"            : c
        ,"document"         : d
        ,"archive"          : e
        ,"model"            : f
        ,"exotic"           : g}
    )
    (defun UDC_DPDC|VerumRoles:object{DpdcUdcV2.DPDC|VerumRoles}
        (a:[string] b:[string] c:[string] d:[string] e:string f:string g:[string] h:[string] i:[string] j:string k:[string])
        {"a-frozen"                 : a
        ,"r-exemption"              : b
        ,"r-nft-add-quantity"       : c
        ,"r-nft-burn"               : d
        ,"r-nft-create"             : e
        ,"r-nft-recreate"           : f
        ,"r-nft-update"             : g
        ,"r-modify-creator"         : h
        ,"r-modify-royalties"       : i
        ,"r-set-new-uri"            : j
        ,"r-transfer"               : k}
    )
    (defun UDC_DPSF|AccountRoles:object{DpdcUdcV2.DPSF|AccountRoles}
        (a:object{DpdcUdcV2.AccountRoles} b:bool c:string d:string)
        {"roles"                : a
        ,"role-nft-add-quantity": b
        ,"id"                   : c
        ,"account"              : d}
    )
    (defun UDC_DPNF|AccountRoles:object{DpdcUdcV2.DPNF|AccountRoles}
        (a:object{DpdcUdcV2.AccountRoles} b:string c:string)
        {"roles"                : a
        ,"id"                   : b
        ,"account"              : c}
    )
    (defun UDC_AccountRoles:object{DpdcUdcV2.AccountRoles}
        (a:bool b:bool c:bool d:bool e:bool f:bool g:bool h:bool i:bool j:bool)
        {"frozen"               : a
        ,"role-exemption"       : b
        ,"role-nft-burn"        : c
        ,"role-nft-create"      : d
        ,"role-nft-recreate"    : e
        ,"role-nft-update"      : f
        ,"role-modify-creator"  : g
        ,"role-modify-royalties": h
        ,"role-set-new-uri"     : i
        ,"role-transfer"        : j}
    )
    (defun UDC_DPDC|AccountSupply:object{DpdcUdcV2.DPDC|AccountSupply} 
        (a:string b:string c:integer d:integer)
        {"account"  : a
        ,"id"       : b
        ,"nonce"    : c
        ,"supply"   : d}
    )
    (defun UDC_DPDC|AllowedClassForSetPosition:object{DpdcUdcV2.DPDC|AllowedClassForSetPosition} 
        (a:integer)
        @doc "<C> = AllowedClassForSetPosition"
        {"allowed-sclass"   : a}
    )
    (defun UDC_DPDC|AllowedNonceForSetPosition:object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition} 
        (a:[integer])
        @doc "<N> = AllowedNonceForSetPosition"
        {"allowed-nonces"   : a}
    )
    (defun UDC_DPDC|Set:object{DpdcUdcV2.DPDC|Set}
        (
            a:integer b:string c:decimal d:integer e:bool f:bool g:bool
            h:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}]
            i:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}]
            j:object{DpdcUdcV2.DPDC|NonceData}
            k:object{DpdcUdcV2.DPDC|NonceData}
        )
        @doc "<S> = Set"
        {"set-class"                    : a
        ,"set-name"                     : b
        ,"set-score-multiplier"         : c
        ,"nonce-of-set"                 : d
        ,"iz-active"                    : e
        ,"primordial"                   : f
        ,"composite"                    : g
        ,"primordial-set-definition"    : h
        ,"composite-set-definition"     : i
        ,"nonce-data"                   : j
        ,"split-data"                   : k}
    )
    (defun UDC_ZeroNonceElement:object{DpdcUdcV2.DPDC|NonceElement} ()
        (UDC_NonceElement
            0 0 0 BAR
            (UDC_ZeroNonceData)
            (UDC_ZeroNonceData)
        )
    )
    (defun UDC_ZeroNonceData:object{DpdcUdcV2.DPDC|NonceData} ()
        (UDC_NonceData
            0.0 0.0 BAR BAR (UDC_NoMetaData)
            (UDC_ZeroURI|Type) (UDC_ZeroURI|Data)
            (UDC_ZeroURI|Data) (UDC_ZeroURI|Data)
        )
    )
    (defun UDC_NoMetaData:object{DpdcUdcV2.NonceMetaData} ()
        (UDC_MetaData {})
    )
    (defun UDC_MetaData:object{DpdcUdcV2.NonceMetaData}
        (meta-data:object)
        (UDC_NonceMetaData -1.0 [0] meta-data)
    )
    (defun UDC_ZeroURI|Type:object{DpdcUdcV2.URI|Type} ()
        (UDC_URI|Type false false false false false false false)
    )
    (defun UDC_ZeroURI|Data:object{DpdcUdcV2.URI|Data} ()
        (UDC_URI|Data BAR BAR BAR BAR BAR BAR BAR)
    )
    (defun UDC_NoPrimordialSet:[object{DpdcUdcV2.DPDC|AllowedNonceForSetPosition}] ()
        [(UDC_DPDC|AllowedNonceForSetPosition [0])]
    )
    (defun UDC_NoCompositeSet:[object{DpdcUdcV2.DPDC|AllowedClassForSetPosition}] ()
        [(UDC_DPDC|AllowedClassForSetPosition -1)]
    )
)

;; --- tables for 01_DPDC-UDC.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact ============
(interface BrandingUsageTertiaryV4
    @doc "Exposes Branding Functions for Semi-Fungibles (S) and Non-Fungibles (N)"
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string entity-id:string son:bool logo:string description:string website:string social:[object{BrandingV3.SocialSchema}]))
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string son:bool months:integer))
)
;; DpdcV3: already deployed and unchanged -- see LIVE_INTERFACES

(module DPDC GOV
    @doc "DPDC is the central collectables (NFT/SFT) state module, implementing DpdcV2, \
        \ BrandingUsageTertiaryV2 and OuronetPolicyV2. It owns all the domain tables — \
        \ separate DPSF (SFT) and DPNF (NFT) tables for Properties, Nonces, VerumRoles, \
        \ per-account Roles and AccountSupplies — and is the sole home of the UR_/URH_ \
        \ readers, UEV_ validators, CAP_Owner/Creator gates, and the XE_/XI_/XB_ write \
        \ primitives every other DPDC module routes persistence through. It also handles \
        \ collection branding and exposes the DPDC smart-account governor."
    (implements OuronetPolicyV2)
    (implements BrandingUsageTertiaryV4)
    (implements DpdcV3)
    (defconst GOV|MD_DPDC                               (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|DPDC_ADMIN)))
    (defcap GOV|DPDC_ADMIN ()                           (enforce-guard GOV|MD_DPDC))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|CollectiblesKey ()                       (+ (CT_Namespace) ".dh_sc_dpdc-keyset"))
    (defun GOV|DPDC|SC_NAME ()                          (at 0 ["Σ.μЖâAáпδÃàźфнMAŸôIÌjȘЛδεЬÍБЮoзξ4κΩøΠÒçѺłœщÌĘчoãueUøVlßHšδLτε£σž£ЙLÛòCÎcďьčfğÅηвČïnÊвÞIwÇÝмÉŠвRмWć5íЮzGWYвьżΨπûEÃdйdGЫŁŤČçПχĘŚślьЙŤğLУ0SýЭψȘÔÜнìÆkČѺȘÍÍΛ4шεнÄtИςȘ4"]))
    (defun GOV|DPDC|PBL ()                              (at 0 ["9G.2j95rkomKqd207CDg5yycyKcAy1AqFhjy6D0rCr0Kbwe9E6libtveIHsAIw9F2c43v6IHILIBf62r2LD58xHE09kypyoevL62E81wHL4zj9tIyspf5df82upuBGGKmIsHGuvH86fHMMi99n0htsypL9h3dMHFCIx8ogeynkmCIghxK871rlkas8iDfce7AwAbiajr7H1LHi17mLD7aJu6m7xmcAABkhxtwb4Kqbk8xLpehakyu3AvajgJvtfeysoH67irvplA0as86Jls1r3d3oHms9Maaja9856wzybpthMGs6qDAzacE24skcA30wvm77BLhrdh0ymkl3vbJ9lG641J7ofg5K9gEbHD4ioFHLEajL28qsD4cFEhdDthDzwF8EnBBc74Dikqn9xixFap5Jxhl7D0owz5d9MDJzfjgx3jbdpD3zglsq83iC4fhcpbz3KeAi11Ig2pgIqnmwwqA0Exr5073w7lgzlrw3Ff7Co9uuxbnLuJvlFzgfGeIwM2Dmev1JskqEGK0Ck0B87iagsHFI76HC6sKnwrHnkl0sl8pAf0pbBaw9MbqLs"]))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|DPDC|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DPDC|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|DPDC_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|DPDC_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|DPDC_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|DPDC_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|DALOS:module{OuronetPolicyV2} DALOS)
                (ref-P|BRD:module{OuronetPolicyV2} BRD)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|DPDC|CALLER)))
            )
            (ref-P|DALOS::P|A_AddIMP mg)
            (ref-P|BRD::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst DPDC|SC_KEY                               (GOV|CollectiblesKey))
    (defconst DPDC|SC_NAME                              (GOV|DPDC|SC_NAME))
    (defconst DPDC|SC_STOA-NAME                         "k:xxx")
    (defconst BAR                                       (CT_Bar))
    (defconst FRG                                       1000)
    (deftable DPSF|T|Properties:{DpdcUdcV2.DPDC|Properties})            
    (deftable DPSF|T|Nonces:{DpdcUdcV2.DPDC|NonceElement})              
    (deftable DPSF|T|VerumRoles:{DpdcUdcV2.DPDC|VerumRoles})            
    (deftable DPSF|T|Account:{DpdcUdcV2.DPSF|AccountRoles})             
    (deftable DPSF|T|AccountSupplies:{DpdcUdcV2.DPDC|AccountSupply})    
    (deftable DPNF|T|Properties:{DpdcUdcV2.DPDC|Properties})            
    (deftable DPNF|T|Nonces:{DpdcUdcV2.DPDC|NonceElement})              
    (deftable DPNF|T|VerumRoles:{DpdcUdcV2.DPDC|VerumRoles})            
    (deftable DPNF|T|Account:{DpdcUdcV2.DPNF|AccountRoles})             
    (deftable DPNF|T|AccountSupplies:{DpdcUdcV2.DPDC|AccountSupply})    
    (defcap DPDC|GOV ()
        @doc "Governor Capability for the DPDC Smart DALOS Account"
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap AHU ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ah:string "Ѻ.éXødVțrřĄθ7ΛдUŒjeßćιiXTПЗÚĞqŸœÈэαLżØôćmч₱ęãΛě$êůáØCЗшõyĂźςÜãθΘзШË¥şEÈnxΞЗÚÏÛjDVЪжγÏŽнăъçùαìrпцДЖöŃȘâÿřh£1vĎO£κнβдłпČлÿáZiĐą8ÊHÂßĎЩmEBцÄĎвЙßÌ5Ï7ĘŘùrÑckeñëδšПχÌàî")
            )
            (ref-DALOS::CAP_EnforceAccountOwnership ah)
            (compose-capability (SECURE))
        )
    )
    (defcap DPDC|C>UPDATE-BRD (entity-id:string son:bool)
        @event
        (CAP_Owner entity-id son)
        (compose-capability (P|DPDC|CALLER))
    )
    (defcap DPDC|C>UPGRADE-BRD (entity-id:string son:bool)
        @event
        (CAP_Owner entity-id son)
        (compose-capability (P|DPDC|CALLER))
    )
    (defun CT_Namespace ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_NS_USE)
        )
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UDC_Control:object{DpdcUdcV2.DPDC|Properties}
        (id:string son:bool cu:bool cco:bool ccc:bool casr:bool ctncr:bool cf:bool cw:bool cp:bool)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DPDC-UDC::UDC_DPDC|Properties
                id
                (UR_OwnerKonto id son)
                (UR_CreatorKonto id son)
                (UR_Name id son)
                (UR_Ticker id son)
                cu cco ccc casr ctncr cf cw cp
                (UR_IsPaused id son)
                (UR_NoncesUsed id son)
                (UR_SetClassesUsed id son)
            )
        )
    )
    (defun UC_ParseSignedInteger:integer (value:string)
        @doc "Converts an integer written as string, to integer, working for negative values aswell."
        (let
            (
                (is-negative:bool (= (take 1 value) "-"))
                (abs-str:string (if is-negative (drop 1 value) value))
                (parsed-int:integer (str-to-int abs-str))
            )
            (if is-negative
                (- parsed-int)
                parsed-int
            )
        )
    )
    (defun URH_AS-Keys:[string] (son:bool)
        (keys (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
    )
    (defun UR_Properties:object{DpdcUdcV2.DPDC|Properties} (id:string son:bool)
        (read (if son DPSF|T|Properties DPNF|T|Properties) id)
    )
    (defun UR_OwnerKonto:string (id:string son:bool)
        (at "owner-konto" (UR_Properties id son))
    )
    (defun UR_CreatorKonto:string (id:string son:bool)
        (at "creator-konto" (UR_Properties id son))
    )
    (defun UR_Name:string (id:string son:bool)
        (at "name" (UR_Properties id son))
    )
    (defun UR_Ticker:string (id:string son:bool)
        (at "ticker" (UR_Properties id son))
    )
    (defun UR_CanUpgrade:bool (id:string son:bool)
        (at "can-upgrade" (UR_Properties id son))
    )
    (defun UR_CanChangeOwner:bool (id:string son:bool)
        (at "can-change-owner" (UR_Properties id son))
    )
    (defun UR_CanChangeCreator:bool (id:string son:bool)
        (at "can-change-creator" (UR_Properties id son))
    )
    (defun UR_CanAddSpecialRole:bool (id:string son:bool)
        (at "can-add-special-role" (UR_Properties id son))
    )
    (defun UR_CanTransferNftCreateRole:bool (id:string son:bool)
        (at "can-transfer-nft-create-role" (UR_Properties id son))
    )
    (defun UR_CanFreeze:bool (id:string son:bool)
        (at "can-freeze" (UR_Properties id son))
    )
    (defun UR_CanWipe:bool (id:string son:bool)
        (at "can-wipe" (UR_Properties id son))
    )
    (defun UR_CanPause:bool (id:string son:bool)
        (at "can-pause" (UR_Properties id son))
    )
    (defun UR_IsPaused:bool (id:string son:bool)
        (at "is-paused" (UR_Properties id son))
    )
    (defun UR_NoncesUsed:integer (id:string son:bool)
        (at "nonces-used" (UR_Properties id son))
    )
    (defun UR_SetClassesUsed:integer (id:string son:bool)
        (at "set-classes-used" (UR_Properties id son))
    )
    (defun UR_NonceElement:object{DpdcUdcV2.DPDC|NonceElement} (id:string son:bool nonce:integer)
        (read (if son DPSF|T|Nonces DPNF|T|Nonces) (concat [id BAR (format "{}" [nonce])]))
    )
    (defun UR_NonceClass:integer (id:string son:bool nonce:integer)
        (at "nonce-class" (UR_NonceElement id son (abs nonce)))
    )
    (defun UR_NonceValue:integer (id:string son:bool nonce:integer)
        (at "nonce-value" (UR_NonceElement id son nonce))
    )
    (defun UR_NonceSupply:integer (id:string son:bool nonce:integer)
        @doc "Can be used with negative Nonce Value"
        (if son
            (if (< nonce 0)
                (* FRG (UR_AccountNonceSupply DPDC|SC_NAME id son (abs nonce)))
                (at "nonce-supply" (UR_NonceElement id son (abs nonce)))
            )
            (if (< nonce 0)
                FRG
                (at "nonce-supply" (UR_NonceElement id son (abs nonce)))
            )
        )
    )
    (defun UR_NonceHolder:string (id:string son:bool nonce:integer)
        (at "nonce-holder" (UR_NonceElement id son nonce))
    )
    (defun UR_NativeNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (at "nonce-data" (UR_NonceElement id son nonce))
    )
    (defun UR_SplitNonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (at "split-data" (UR_NonceElement id son nonce))
    )
    (defun UR_NonceData:object{DpdcUdcV2.DPDC|NonceData} (id:string son:bool nonce:integer)
        (if (< nonce 0)
            (UR_SplitNonceData id son (abs nonce))
            (UR_NativeNonceData id son nonce)
        )
    )
    (defun UR_N|Royalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        @doc "Forward-looking hook for the upcoming Escrow/NFT marketplace (not yet built) — no on-chain \
            \ consumer reads this today, unlike UR_N|IgnisRoyalty below, which DPDC-T's transfer pricing \
            \ actively consumes. Confirmed intentional, not dead/unfinished code. DPDC Audit #26M."
        (at "royalty" n)
    )
    (defun UR_N|IgnisRoyalty:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "ignis" n)
    )
    (defun UR_N|Name:string (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "name" n)
    )
    (defun UR_N|Description:string (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "description" n)
    )
    (defun UR_N|MetaData:object{DpdcUdcV2.NonceMetaData} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "meta-data" n)
    )
    (defun UR_N|AssetType:object{DpdcUdcV2.URI|Type} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "asset-type" n)
    )
    (defun UR_N|Primary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-primary" n)
    )
    (defun UR_N|Secondary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-secondary" n)
    )
    (defun UR_N|Tertiary:object{DpdcUdcV2.URI|Data} (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "uri-tertiary" n)
    )
    (defun UR_N|RawScore:decimal (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "score" (UR_N|MetaData n))
    )
    (defun UR_N|Composition:[integer] (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "composition" (UR_N|MetaData n))
    )
    (defun UR_N|RawMetaData:object (n:object{DpdcUdcV2.DPDC|NonceData})
        (at "meta-data" (UR_N|MetaData n))
    )
    (defun UR_VerumRoles:object{DpdcUdcV2.DPDC|VerumRoles} (id:string son:bool)
        (if son
            (read DPSF|T|VerumRoles id)
            (read DPNF|T|VerumRoles id)
        )
    )
    (defun UR_Verum1:[string] (id:string son:bool)
        (at "a-frozen" (UR_VerumRoles id son))
    )
    (defun UR_Verum2:[string] (id:string son:bool)
        (at "r-exemption" (UR_VerumRoles id son))
    )
    (defun UR_Verum3:[string] (id:string son:bool)
        (at "r-nft-add-quantity" (UR_VerumRoles id son))
    )
    (defun UR_Verum4:[string] (id:string son:bool)
        (at "r-nft-burn" (UR_VerumRoles id son))
    )
    (defun UR_Verum5:string (id:string son:bool)
        (at "r-nft-create" (UR_VerumRoles id son))
    )
    (defun UR_Verum6:string (id:string son:bool)
        (at "r-nft-recreate" (UR_VerumRoles id son))
    )
    (defun UR_Verum7:[string] (id:string son:bool)
        (at "r-nft-update" (UR_VerumRoles id son))
    )
    (defun UR_Verum8:[string] (id:string son:bool)
        (at "r-modify-creator" (UR_VerumRoles id son))
    )
    (defun UR_Verum9:[string] (id:string son:bool)
        (at "r-modify-royalties" (UR_VerumRoles id son))
    )
    (defun UR_Verum10:string (id:string son:bool)
        (at "r-set-new-uri" (UR_VerumRoles id son))
    )
    (defun UR_Verum11:[string] (id:string son:bool)
        (at "r-transfer" (UR_VerumRoles id son))
    )
    (defun URv_GetVerumChain:[string] (id:string son:bool rp:integer)
        (enforce (contains rp [1 2 3 4 7 8 9 11]) "Invalid Position for Multi Verum")
        (cond
            ((= rp 1) (UR_Verum1 id son))
            ((= rp 2) (UR_Verum2 id son))
            ((= rp 3) (UR_Verum3 id son))
            ((= rp 4) (UR_Verum4 id son))
            ((= rp 7) (UR_Verum7 id son))
            ((= rp 8) (UR_Verum8 id son))
            ((= rp 9) (UR_Verum9 id son))
            ((= rp 11) (UR_Verum11 id son))
            [BAR]
        )
    )
    (defun UR_IzAccount:bool (account:string id:string son:bool)
        (let
            (
                (trial 
                    (if son
                        (try false (read DPSF|T|Account (concat [id BAR account])))
                        (try false (read DPNF|T|Account (concat [id BAR account])))
                    )
                ) 
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun UR_CA|R:object{DpdcUdcV2.AccountRoles} (id:string son:bool account:string)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (f:bool false)
            )
            (if son
                (with-default-read DPSF|T|Account (concat [id BAR account])
                    { "roles" : (ref-DPDC-UDC::UDC_AccountRoles f f f f f f f f f f)}
                    { "roles" := rolez}
                    rolez
                )
                (with-default-read DPNF|T|Account (concat [id BAR account])
                    { "roles" : (ref-DPDC-UDC::UDC_AccountRoles f f f f f f f f f f)}
                    { "roles" := rolez}
                    rolez
                )
            )
        )
    )
    (defun UR_CA|R-AddQuantity:bool (id:string account:string)
        (with-default-read DPSF|T|Account (concat [id BAR account])
            { "role-nft-add-quantity" : false}
            { "role-nft-add-quantity" := rnaq }
            rnaq
        )
    )
    (defun UR_CA|R-Frozen:bool (id:string son:bool account:string)
        (at "frozen" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Exemption:bool (id:string son:bool account:string)
        (at "role-exemption" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Burn:bool (id:string son:bool account:string)
        (at "role-nft-burn" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Create:bool (id:string son:bool account:string)
        (at "role-nft-create" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Recreate:bool (id:string son:bool account:string)
        (at "role-nft-recreate" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Update:bool (id:string son:bool account:string)
        (at "role-nft-update" (UR_CA|R id son account))
    )
    (defun UR_CA|R-ModifyCreator:bool (id:string son:bool account:string)
        (at "role-modify-creator" (UR_CA|R id son account))
    )
    (defun UR_CA|R-ModifyRoyalties:bool (id:string son:bool account:string)
        (at "role-modify-royalties" (UR_CA|R id son account))
    )
    (defun UR_CA|R-SetUri:bool (id:string son:bool account:string)
        (at "role-set-new-uri" (UR_CA|R id son account))
    )
    (defun UR_CA|R-Transfer:bool (id:string son:bool account:string)
        (at "role-transfer" (UR_CA|R id son account))
    )
    (defun UR_AccountSupply:object{DpdcUdcV2.DPDC|AccountSupply} (account:string id:string son:bool nonce:integer)
        (read
            (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies)
            (concat [account BAR id BAR (format "{}" [nonce])])
        )
    )
    (defun UR_AccountNonceSupply:integer (account:string id:string son:bool nonce:integer)
        @doc "Returns the Supply of a Nonce on an account, returning -1 if no supply is detected \
        \ If the Account exists and has no supply, it would return as 0."
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (zs:object{DpdcUdcV2.DPDC|AccountSupply} (ref-DPDC-UDC::UDC_DPDC|AccountSupply BAR BAR -1 -1))
            )
            (at "supply" (try zs (UR_AccountSupply account id son nonce)))
        )
    )
    (defun UR_AccountNoncesSupplies:[integer] (account:string id:string son:bool nonces:[integer])
        @doc "Returns the Supplies of the <nonces> used in the input"
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            (fold
                (lambda
                    (acc:[integer] element:integer)
                    (ref-U|LST::UC_AppL acc (UR_AccountNonceSupply account id son element))
                )
                []
                nonces
            )
        ) 
    )
    (defun URH_HeldCollectables:[string] (account:string son:bool)
        @doc "Returns all Collectables that are registered for a given <account>"
        (map (at "id")
            (select (if son DPSF|T|Account DPNF|T|Account) ["id"]
                (where "account" (= account))
            )
        )
    )
    (defun URH_ExistingCollectables:[string] (dpdc:string son:bool)
        @doc "Returns all Ouronet Accounts that are registered for a given <dpdc>"
        (map (at "account")
            (select (if son DPSF|T|Account DPNF|T|Account) ["account"]
                (where "id" (= dpdc))
            )
        )
    )
    (defun URH_OwnedCollectables:[string] (account:string son:bool)
        @doc "Returns all Collectables that can be managed by the given <account>"
        (map (at "id")
            (select (if son DPSF|T|Properties DPNF|T|Properties) ["id"]
                (where "owner-konto" (= account))
            )
        )
    )
    (defun URH_AccountNonces:[integer] (account:string id:string son:bool)
        (let 
            (
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (results 
                    (map (at "nonce")
                        (filter
                            (lambda (x) (> (at "supply" x) 0))
                            (select tbl ["nonce" "supply"]
                                (and?
                                    (where "id" (= id))
                                    (where "account" (= account))
                                )
                            )
                        )
                    )
                )
            )
            (if (= (length results) 0) 
                [] 
                results
            )
        )
    )
    (defun URH_AccountNoncesWithSupplies:[object] (account:string id:string son:bool)
        @doc "Returns an object with keys <nonce> and <supply> with the required data"
        (let 
            (
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (results 
                    (select tbl ["nonce" "supply"]
                        (and?
                            (where "id" (= id))
                            (where "account" (= account))
                        )
                    )
                )
            )
            (if (= (length results) 0)
                []
                (filter (lambda (x) (> (at "supply" x) 0)) results)
            )
        )
    )
    (defun URCi_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (entity-id:string son:bool)
        @doc "Cost preview for C_UpdatePendingBranding (Branding tier; son->4.0 else 5.0)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner:string (UR_OwnerKonto entity-id son))
                (multiplier:decimal (if son 4.0 5.0))
            )
            (ref-IGNIS::UDC_BrandingCumulator owner multiplier)
        )
    )
    (defun URCi_UpgradeBranding:decimal (months:integer)
        @doc "Cost preview for C_UpgradeBranding (delegates to BRD single source; \
            \ the exec path bills the same value via ref-BRD::XE_UpgradeBranding)."
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
            )
            (ref-BRD::URCi_UpgradeBranding months)
        )
    )
    (defun UEV_id (id:string son:bool)
        (if son
            (with-default-read DPSF|T|Properties id
                { "nonces-used"   : -1 }
                { "nonces-used"   := ne }
                (enforce (>= ne 0) (format "DPSF ID {} does not exist" [id]))
            )
            (with-default-read DPNF|T|Properties id
                { "nonces-used"   : -1 }
                { "nonces-used"   := ne }
                (enforce (>= ne 0) (format "DPNF ID {} does not exist" [id]))
            )
        )
    )
    (defun UEV_NonceMapper (id:string son:bool nonces:[integer])
        (map
            (lambda
                (idx:integer)
                (UEV_Nonce id son (at idx nonces))
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    (defun UEV_Nonce (id:string son:bool nonce:integer)
        @doc "Validates a nonce for the given DPDC id. \
            \ SHADOWED-GUARD FIX: all three predicates used to sit in ONE enforce BELOW a \
            \ <UR_NonceValue> binding. That reader hard-reads DPSF|T|Nonces / DPNF|T|Nonces \
            \ keyed by the nonce itself, and Pact evaluates let bindings before the body - so \
            \ nonce 0 or any nonce above <nonces-used> aborted on 'row not found' and NONE of \
            \ the three predicates was reachable for any input. \
            \ The two INPUT guards now run before the keyed read; the third is kept after it as \
            \ a data-integrity assertion. Message is unchanged on every path."
        (let
            (
                (an:integer (abs nonce))
                (nu:integer (UR_NoncesUsed id son))
            )
            (enforce (and (!= an 0) (<= an nu)) "Invalid Nonce Value")
            (enforce (= an (UR_NonceValue id son an)) "Invalid Nonce Value")
        )
    )
    (defun UEV_CanUpgradeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanUpgrade id son))
            )
            (enforce x (format "{} properties cannot be upgraded" [id]))
        )
    )
    (defun UEV_CanPauseON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanPause id son))
            )
            (enforce x (format "{} cannot be paused" [id]))
        )
    )
    (defun UEV_CanAddSpecialRoleON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanAddSpecialRole id son))
            )
            (enforce x (format "For {} no special roles can be added" [id]))
        )
    )
    (defun UEV_ToggleSpecialRole (id:string son:bool toggle:bool)
        (if toggle
            (UEV_CanAddSpecialRoleON id son)
            true
        )
    )
    (defun UEV_CanFreezeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanFreeze id son))
            )
            (enforce x (format "{} cannot be freezed" [id]))
        )
    )
    (defun UEV_CanWipeON (id:string son:bool)
        (let
            (
                (x:bool (UR_CanWipe id son))
            )
            (enforce x (format "{} cannot be wiped" [id]))
        )
    )
    (defun UEV_PauseState (id:string son:bool state:bool)
        (let
            (
                (x:bool (UR_IsPaused id son)) 
            )
            (if state
                (enforce x (format "{} is already unpaused" [id]))
                (enforce (not x) (format "{} is already paused" [id]))
            )
        )
    )
    (defun UEV_AccountAddQuantityState (id:string account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-AddQuantity id account))
            )
            (enforce (= x state) (format "Add Quantity Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountFreezeState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Frozen id son account))
            )
            (enforce (= x state) (format "Frozen for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountExemptionState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Exemption id son account))
            )
            (enforce (= x state) (format "Exemption Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountBurnState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Burn id son account))
            )
            (enforce (= x state) (format "NFT Burn Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountUpdateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Update id son account))
            )
            (enforce (= x state) (format "NFT Update Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountModifyCreatorState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-ModifyCreator id son account))
            )
            (enforce (= x state) (format "Modify Creator Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountModifyRoyaltiesState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-ModifyRoyalties id son account))
            )
            (enforce (= x state) (format "Modify Royalties Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountTransferState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Transfer id son account))
            )
            (enforce (= x state) (format "Transfer Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountCreateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Create id son account))
            )
            (enforce (= x state) (format "Create Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountRecreateState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-Recreate id son account))
            )
            (enforce (= x state) (format "Recreate Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_AccountSetUriState (id:string son:bool account:string state:bool)
        (let
            (
                (x:bool (UR_CA|R-SetUri id son account))
            )
            (enforce (= x state) (format "Set Uri Role for {} on Account {} must be set to {} for exec" [id account state]))
        )
    )
    (defun UEV_Royalty (royalty:decimal)
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-U|DALOS::UEV_Fee royalty)
        )
    )
    (defun UEV_IgnisRoyalty (royalty:decimal)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (ignis-pr:integer (ref-DPTF::UR_Decimals ignis-id))
            )
            (enforce
                (= (floor royalty ignis-pr) royalty)
                (format "The Ignis input amount of {} is not conform with its precision" [royalty])
            )
        )
    )
    (defun UEV_Name (name:string)
        @doc "Bounds a nonce's free-text name. See DPDC Audit #12Hb."
        (enforce
            (<= (length name) 256)
            (format "Nonce name cannot exceed 256 characters (got {})" [(length name)])
        )
    )
    (defun UEV_Description (description:string)
        @doc "Bounds a nonce's free-text description: max 1024 words, max 256 characters per \
            \ word. See DPDC Audit #12Hb."
        (let*
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (words:[string]
                    (if (= (length description) 0)
                        []
                        (ref-U|LST::UC_SplitString " " description)
                    )
                )
                (word-count:integer (length words))
            )
            (enforce
                (<= word-count 1024)
                (format "Nonce description cannot exceed 1024 words (got {})" [word-count])
            )
            (enforce
                (fold (and) true (map (lambda (w:string) (<= (length w) 256)) words))
                "Every word in a nonce description must be 256 characters or fewer"
            )
        )
    )
    (defun UEV_MetaDataBag (meta-data:object)
        @doc "Coarse anti-bloat ceiling on the free-form NFT trait bag consumed by AQP-ANK/AQP-SCORE \
            \ for trait scoring — total serialized size, since Pact cannot enumerate an untyped \
            \ object's keys for a precise per-key/per-value check. See DPDC Audit #12Hb."
        (enforce
            (<= (length (format "{}" [meta-data])) 8192)
            "Nonce meta-data is too large (8192 character serialized ceiling)"
        )
    )
    (defun UEV_AssetType (asset-type:object{DpdcUdcV2.URI|Type})
        @doc "At least one of the 7 asset-type flags must be set; any combination up to all 7 \
            \ simultaneously is valid. See DPDC Audit #12Hb."
        (enforce
            (fold (or) false
                [
                    (at "image" asset-type)    (at "audio" asset-type)
                    (at "video" asset-type)    (at "document" asset-type)
                    (at "archive" asset-type)  (at "model" asset-type)
                    (at "exotic" asset-type)
                ]
            )
            "At least one asset-type flag must be set"
        )
    )
    (defun UEV_UriData (u:object{DpdcUdcV2.URI|Data})
        @doc "Bounds every link string in a URI|Data bundle (uri-primary/secondary/tertiary each \
            \ carry one — primary/high-res/thumbnail tiers of the same element) to 2048 characters — \
            \ generous for any real link/CID, blocks raw payloads hiding in a link field. \
            \ See DPDC Audit #12Hb."
        (enforce
            (fold (and) true
                (map (lambda (l:string) (<= (length l) 2048))
                    [
                        (at "image" u)    (at "audio" u)
                        (at "video" u)    (at "document" u)
                        (at "archive" u)  (at "model" u)
                        (at "exotic" u)
                    ]
                )
            )
            "A URI link string exceeds the 2048 character limit"
        )
    )
    (defun UEV_NftNonceExistance (id:string nonce:integer existance:bool)
        (let
            (
                (x:string (UR_NonceHolder id false nonce))
                (ft:string (format "NFT {} Nonce {} must have Existance set to {} for Operation" [id nonce existance]))
            )
            (if (> nonce 0)
                (if existance
                    (enforce (!= x BAR) ft)
                    (enforce (= x BAR) ft)
                )
                (let
                    (
                        (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                        (split-data:object{DpdcUdcV2.DPDC|NonceData} (UR_SplitNonceData id false nonce))
                        (znd:object{DpdcUdcV2.DPDC|NonceData} (ref-DPDC-UDC::UDC_ZeroNonceData))
                    )
                    (if existance
                        (enforce (!= split-data znd) ft)
                        (enforce (= split-data znd) ft)
                    )
                )
            )
        )
    )
    (defun UEV_NonceQuantityInclusion (account:string id:string son:bool nonce:integer amount:integer)
        (let
            (
                (nonce-supply:integer (UR_AccountNonceSupply account id son nonce))
            )
            (if (or son (< nonce 0))
                (enforce 
                    (<= amount nonce-supply) 
                    (format 
                        "Account {} doesnt hold {} {} Nonce {} in sufficient quantity for Operation!" 
                        [account (if son "SFT" "NFT") id nonce]
                    )
                )
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nft-holder:string (UR_NonceHolder id false nonce))
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount account))
                    )
                    (enforce (= sa nft-holder)
                        (format "Account {} doesnt hold NFT {} Nonce {}" [account id nonce]))
                    (enforce (<= amount nonce-supply)
                        (format "Account {} is not the full-account holder of NFT {} Nonce {}"
                            [account id nonce]))
                )
            )
        )
    )
    (defun UEV_NonceQuantityInclusionMapper (account:string id:string son:bool nonces:[integer] amounts:[integer])
        (map
            (lambda
                (idx:integer)
                (UEV_NonceQuantityInclusion account id son (at idx nonces) (at idx amounts))
            )
            (enumerate 0 (- (length nonces) 1))
        )
    )
    (defun UEV_ExecutorIsOwnerKonto (executor:string entity-id:string son:bool)
        @doc "BINDS <executor> to <entity-id>'s owner, across BOTH collectable kinds. \
            \ \
            \ Ownership is proven INDIRECTLY: DPDC|C>UPDATE-BRD / C>UPGRADE-BRD call CAP_Owner, \
            \ which enforces ownership of the DERIVED (UR_OwnerKonto entity-id son) -- HANDOFF \
            \ 4g. This supplies the other half, that the account the caller NAMED is that owner. \
            \ \
            \ <son> IS PART OF THE KEY, not decoration. DPSF and DPNF are separate tables and a \
            \ given id can exist in both, so an owner lookup without <son> is a lookup of a \
            \ different token. Reading through UR_OwnerKonto with the same pair the capability \
            \ uses is what stops the binder and the enforce disagreeing about which token they \
            \ are talking about. \
            \ (patron/executor canon 2.2, indirect route named.)"
        (enforce (= executor (UR_OwnerKonto entity-id son))
            "Executor is not the Entity Owner")
    )
    (defun CAP_Owner (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_OwnerKonto id son))
        )
    )
    (defun CAP_Creator (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Creator Ownership"
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_CreatorKonto id son))
        )
    )
    (defun CAP_OwnerOrCreator (id:string son:bool)
        @doc "Enforces DPSF or DPNF Token ID Owner or Creator Ownership"
        (enforce-one
            (format "Owner or Creator for {} {} not verified" [(if son "DPSF" "DPNF") id])
            [
                (enforce-guard (create-user-guard (CAP_Owner id son)))
                (enforce-guard (create-user-guard (CAP_Creator id son)))
            ]
        )
    )
    (defun XBv_DeployAccountSFT
        (
            account:string id:string
            input-rnaq:bool f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id true)
            (with-default-read DPSF|T|Account (concat [id BAR account])
                (ref-DPDC-UDC::UDC_DPSF|AccountRoles
                    (ref-DPDC-UDC::UDC_AccountRoles f re rnb rnc rnr rnu rmc rmr rsnu rt)
                    input-rnaq
                    id account
                )
                {"roles"                    := r
                ,"role-nft-add-quantity"    := rnaq
                ,"id"                       := i
                ,"account"                  := a}
                (write DPSF|T|Account (concat [id BAR account])
                    (ref-DPDC-UDC::UDC_DPSF|AccountRoles r rnaq i a)
                )
            )
        )
    )
    (defun XBv_DeployAccountNFT 
        (
            account:string id:string
            f:bool re:bool rnb:bool rnc:bool rnr:bool
            rnu:bool rmc:bool rmr:bool rsnu:bool rt:bool
        )
        (P|UEV_IMC)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
            )
            (ref-DALOS::UEV_EnforceAccountExists account)
            (UEV_id id false)
            (with-default-read DPNF|T|Account (concat [id BAR account])
                (ref-DPDC-UDC::UDC_DPNF|AccountRoles
                    (ref-DPDC-UDC::UDC_AccountRoles f re rnb rnc rnr rnu rmc rmr rsnu rt)
                    id account
                )
                {"roles"                    := r
                ,"id"                       := i
                ,"account"                  := a}
                (write DPNF|T|Account (concat [id BAR account])
                    (ref-DPDC-UDC::UDC_DPNF|AccountRoles r i a)
                )
            )
        )
    )
    (defun XE_DeployAccountWNE (account:string id:string son:bool)
        (P|UEV_IMC)
        (let
            (
                (collection-account-exists:bool (UR_IzAccount account id son))
                (f:bool false)
            )
            (if (not collection-account-exists)
                (if son
                    (XBv_DeployAccountSFT account id f f f f f f f f f f f)
                    (XBv_DeployAccountNFT account id f f f f f f f f f f)
                )
                true
            )
        )
    )
    (defun XE_U|Rnaq (id:string account:string toggle)
        (P|UEV_IMC)
        (update DPSF|T|Account (concat [id BAR account])
            {"role-nft-add-quantity" : toggle}
        )
    )
    (defun XI_U|AccountRoles (id:string son:bool account:string new-roles:object{DpdcUdcV2.AccountRoles})
        (require-capability (SECURE))
        (if son
            (update DPSF|T|Account (concat [id BAR account])
                {"roles" : new-roles}
            )
            (update DPNF|T|Account (concat [id BAR account])
                {"roles" : new-roles}
            )
        )
    )
    (defun XE_I|Collection
        (id:string son:bool idp:object{DpdcUdcV2.DPDC|Properties})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|Properties id idp)
            (insert DPNF|T|Properties id idp)
        )
    )
    (defun XE_U|Specs (id:string son:bool specs:object{DpdcUdcV2.DPDC|Properties})
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id specs)
            (update DPNF|T|Properties id specs)
        )
    )
    (defun XE_U|IsPaused (id:string son:bool toggle:bool)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"is-paused" : toggle})
            (update DPNF|T|Properties id {"is-paused" : toggle})
        )
    )
    (defun XE_U|NoncesUsed (id:string son:bool new-nv:integer)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"nonces-used" : new-nv})
            (update DPNF|T|Properties id {"nonces-used" : new-nv})
        )
    )
    (defun XE_U|SetClassesUsed (id:string son:bool new-nsc:integer)
        (P|UEV_IMC)
        (if son
            (update DPSF|T|Properties id {"set-classes-used" : new-nsc})
            (update DPNF|T|Properties id {"set-classes-used" : new-nsc})
        )
    )
    (defun XE_I|CollectionElement (id:string son:bool nonce-value:integer ned:object{DpdcUdcV2.DPDC|NonceElement})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) ned)
            (insert DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) ned)
        )
    )
    (defun XE_U|NonceSupply (id:string nonce-value:integer new-supply:integer)
        (P|UEV_IMC)
        (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-supply" : new-supply})
    )
    (defun XE_U|NonceHolder (id:string nonce-value:integer new-holder-account:string)
        (P|UEV_IMC)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (iz-bar:bool (if (= new-holder-account BAR) true false))
                (sh:string
                    (if iz-bar
                        BAR
                        (ref-I|OURONET::OI|UC_ShortAccount new-holder-account)
                    )
                )
            )
            (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-holder" : sh})
        )
    )
    (defun XE_U|NonceOrSplitData (id:string son:bool nonce-value:integer nos:bool nd:object{DpdcUdcV2.DPDC|NonceData} )
        (P|UEV_IMC)
        (if nos
            (if son
                (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-data" : nd})
                (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"nonce-data" : nd})
            )
            (if son
                (update DPSF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"split-data" : nd})
                (update DPNF|T|Nonces (concat [id BAR (format "{}" [nonce-value])]) {"split-data" : nd})
            )
        )
    )
    (defun XE_I|VerumRoles (id:string son:bool verum-chain:object{DpdcUdcV2.DPDC|VerumRoles})
        (P|UEV_IMC)
        (if son
            (insert DPSF|T|VerumRoles id verum-chain)
            (insert DPNF|T|VerumRoles id verum-chain)
        )
    )
    (defun XI_U|VerumRole1 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"a-frozen" : ul})
            (update DPNF|T|VerumRoles id {"a-frozen" : ul})
        )
    )
    (defun XI_U|VerumRole2 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-exemption" : ul})
            (update DPNF|T|VerumRoles id {"r-exemption" : ul})
        )
    )
    (defun XI_U|VerumRole3 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-add-quantity" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-add-quantity" : ul})
        )
    )
    (defun XI_U|VerumRole4 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-burn" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-burn" : ul})
        )
    )
    (defun XI_U|VerumRole5 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-create" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-create" : ul})
        )
    )
    (defun XI_U|VerumRole6 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-recreate" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-recreate" : ul})
        )
    )
    (defun XI_U|VerumRole7 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-nft-update" : ul})
            (update DPNF|T|VerumRoles id {"r-nft-update" : ul})
        )
    )
    (defun XI_U|VerumRole8 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-modify-creator" : ul})
            (update DPNF|T|VerumRoles id {"r-modify-creator" : ul})
        )
    )
    (defun XI_U|VerumRole9 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-modify-royalties" : ul})
            (update DPNF|T|VerumRoles id {"r-modify-royalties" : ul})
        )
    )
    (defun XI_U|VerumRole10 (id:string son:bool ul:string)
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-set-new-uri" : ul})
            (update DPNF|T|VerumRoles id {"r-set-new-uri" : ul})
        )
    )
    (defun XI_U|VerumRole11 (id:string son:bool ul:[string])
        (require-capability (SECURE))
        (if son
            (update DPSF|T|VerumRoles id {"r-transfer" : ul})
            (update DPNF|T|VerumRoles id {"r-transfer" : ul})
        )
    )
    (defun XE_U|Frozen (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"frozen" : toggle}
                    (remove "frozen" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|Exemption (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-exemption" : toggle}
                    (remove "role-exemption" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|Burn (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-burn" : toggle}
                    (remove "role-nft-burn" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|Create (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-create" : toggle}
                    (remove "role-nft-create" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|Recreate (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-recreate" : toggle}
                    (remove "role-nft-recreate" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|Update (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-nft-update" : toggle}
                    (remove "role-nft-update" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|ModifyCreator (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-modify-creator" : toggle}
                    (remove "role-modify-creator" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|ModifyRoyalties (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-modify-royalties" : toggle}
                    (remove "role-modify-royalties" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|SetNewUri (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-set-new-uri" : toggle}
                    (remove "role-set-new-uri" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|Transfer (id:string son:bool account:string toggle:bool)
        (P|UEV_IMC)
        (with-capability (SECURE) 
            (XI_U|AccountRoles id son account
                (+
                    {"role-transfer" : toggle}
                    (remove "role-transfer" (UR_CA|R id son account))
                )
            )
        )
    )
    (defun XE_U|VerumRoles (id:string son:bool rp:integer aor:bool account:string)
        (P|UEV_IMC)
        (if (contains rp [5 6 10])
            (if aor
                (with-capability (SECURE)
                    (cond
                        ((= rp 5) (XI_U|VerumRole5 id son account))
                        ((= rp 6) (XI_U|VerumRole6 id son account))
                        ((= rp 10) (XI_U|VerumRole10 id son account))
                        true
                    )
                )
                true
            )
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (current-verum-chain:[string] (URv_GetVerumChain id son rp))
                    (ul:[string] (ref-U|DALOS::UCv_NewRoleList current-verum-chain account aor))
                )
                (with-capability (SECURE)
                    (cond
                        ((= rp 1) (XI_U|VerumRole1 id son ul))
                        ((= rp 2) (XI_U|VerumRole2 id son ul))
                        ((= rp 3) (XI_U|VerumRole3 id son ul))
                        ((= rp 4) (XI_U|VerumRole4 id son ul))
                        ((= rp 7) (XI_U|VerumRole7 id son ul))
                        ((= rp 8) (XI_U|VerumRole8 id son ul))
                        ((= rp 9) (XI_U|VerumRole9 id son ul))
                        ((= rp 11) (XI_U|VerumRole11 id son ul))
                        true
                    )
                )
            )
        )
    )
    (defun XE_W|Supply (account:string id:string son:bool nonce-value:integer amount:integer)
        (P|UEV_IMC)
        (let
            (
                (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                (tbl (if son DPSF|T|AccountSupplies DPNF|T|AccountSupplies))
                (ki:string (concat [account BAR id BAR (format "{}" [nonce-value])]) )
            )
            (with-default-read tbl ki
                (ref-DPDC-UDC::UDC_DPDC|AccountSupply account id nonce-value -1)
                {"account"  := a
                ,"id"       := b
                ,"nonce"    := c
                ,"supply"   := d}
                (write tbl ki
                    (ref-DPDC-UDC::UDC_DPDC|AccountSupply a b c amount)
                )
            )
        )
    )
    (defun AU_SFTs (kis:[string])
        (with-capability (AHU)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (map
                    (lambda
                        (ki:string)
                        (let
                            (
                                (str-lst:[string] (ref-U|LST::UC_SplitString BAR ki))
                                (l:integer (length str-lst))
                                (account:string 
                                    (at 0 str-lst))
                                (id:string 
                                    (if (= l 3)
                                        (at 1 str-lst)
                                        (concat [(at 1 str-lst) BAR (at 2 str-lst)])
                                    )
                                )
                                (read-nonce:string
                                    (if (= l 3)
                                        (at 2 str-lst)
                                        (at 3 str-lst)
                                    )
                                )   
                                (nonce:integer (UC_ParseSignedInteger read-nonce))
                            )
                            (update DPSF|T|AccountSupplies ki
                                {"account"  : account
                                ,"id"       : id
                                ,"nonce"    : nonce}
                            )
                        )
                    )
                    kis
                )
            )
        )
    )
    (defun AU_NFTs (kis:[string])
        (with-capability (AHU)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                )
                (map
                    (lambda
                        (ki:string)
                        (let
                            (
                                (str-lst:[string] (ref-U|LST::UC_SplitString BAR ki))
                                (account:string (at 0 str-lst))
                                (id:string  (at 1 str-lst)) 
                                (nonce:integer (UC_ParseSignedInteger (at 2 str-lst)))
                            )
                            (update DPNF|T|AccountSupplies ki
                                {"account"  : account
                                ,"id"       : id
                                ,"nonce"    : nonce}
                            )
                        )
                    )
                    kis
                )
            )
        )
    )
    (defun AU_Accounts (keyz:[string] son:bool)
        @doc "Get <keyz> with <(keys (if son DPSF|T|Account DPNF|T|Account))>, or update one a time"
        (with-capability (AHU)
            (map
                (lambda
                    (idx:integer)
                    (AU_Account (at idx keyz) son)
                )
                (enumerate 0 (- (length keyz) 1))
            )
        )
    )
    (defun AU_Account (ky:string son:bool)
        (require-capability (SECURE))
        (update (if son DPSF|T|Account DPNF|T|Account) ky
            {"id"       : (drop -163 ky)
            ,"account"  : (take -162 ky)}
        )
    )
    (defun AU_Properties (ids:[string] son:bool)
        @doc "Get <ids> with <(keys (if son DPSF|T|Properties DPNF|T|Properties))>, or update one a time"
        (with-capability (AHU)
            (map
                (lambda
                    (idx:integer)
                    (AU_Property (at idx ids) son)
                )
                (enumerate 0 (- (length ids) 1))
            )
        )
    )
    (defun AU_Property (id:string son:bool)
        (require-capability (SECURE))
        (update (if son DPSF|T|Properties DPNF|T|Properties) id
            {"id"       : id}
        )
    )
    (defun C_UpdatePendingBranding:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string entity-id:string son:bool logo:string description:string website:string social:[object{BrandingV3.SocialSchema}])
        @doc "ATTRIBUTION (patron/executor canon 2.2, 2026-09-22). The AUTHORITY is collectable \
            \ ownership -- DPDC|C>UPDATE-BRD calls CAP_Owner, which enforces on the DERIVED \
            \ (UR_OwnerKonto entity-id son) and names no actor: HANDOFF 4g. \
            \ UEV_ExecutorIsOwnerKonto supplies the missing half and the ownership enforce is \
            \ KEPT, not replaced."
        (P|UEV_IMC)
        (UEV_ExecutorIsOwnerKonto executor entity-id son)
        (let
            (
                (ref-BRD:module{BrandingV3} BRD)
                (owner:string (UR_OwnerKonto entity-id son))
                (multiplier:decimal (if son 4.0 5.0))
            )
            (with-capability (DPDC|C>UPDATE-BRD entity-id son)
                (ref-BRD::XE_UpdatePendingBranding entity-id logo description website social)
                (URCi_UpdatePendingBranding entity-id son)
            )
        )
    )
    (defun C_UpgradeBranding (patron:string executor:string entity-id:string son:bool months:integer)
        @doc "ATTRIBUTION: as C_UpdatePendingBranding -- CAP_Owner enforces on the DERIVED \
            \ (UR_OwnerKonto entity-id son), so the actor is supplied by \
            \ UEV_ExecutorIsOwnerKonto. (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIsOwnerKonto executor entity-id son)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-BRD:module{BrandingV3} BRD)
                (owner:string (UR_OwnerKonto entity-id son))
                (stoa-payment:decimal
                    (with-capability (DPDC|C>UPGRADE-BRD entity-id son)
                        (ref-BRD::XE_UpgradeBranding entity-id owner months)
                    )
                )
            )
            (ref-IGNIS::XB_CollectStoaWithTrigger patron stoa-payment false)
        )
    )
)

;; --- tables for 02_DPDC.pact (12 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DPSF|T|Properties)
;; (create-table DPSF|T|Nonces)
;; (create-table DPSF|T|VerumRoles)
;; (create-table DPSF|T|Account)
;; (create-table DPSF|T|AccountSupplies)
;; (create-table DPNF|T|Properties)
;; (create-table DPNF|T|Nonces)
;; (create-table DPNF|T|VerumRoles)
;; (create-table DPNF|T|Account)
;; (create-table DPNF|T|AccountSupplies)

