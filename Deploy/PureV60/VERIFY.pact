;; ===========================================================================================
;;  PureV60 — POST-DEPLOY VERIFICATION. Paste this as a READ (local/dirty) call.
;;  EVERY VALUE BELOW MUST MATCH. One mismatch = that transaction did not land. DO NOT SEAL.
;; ===========================================================================================
(let
  ( (f    "CustodiansVault-ps_bB-76OYCJ")
    (sid  "T|AncientHoldingsBronze-zYrSXr1F0TUa|AncientHoldingsSilver-zYrSXr1F0TUa|AncientHoldingsGolden-zYrSXr1F0TUa")
    (pool "CustodiansPool-ps_bB-76OYCJ") )
  { ;;---- TX 01..05: the modules. A `no such member` here means the module did not land.
    "01_fee_floor_tier0"      : (ouronet-ns.AQP-DSA.UC_AgencyFeeFloor 0)            ;; MUST BE 50
  , "01_fee_floor_tier77"     : (ouronet-ns.AQP-DSA.UC_AgencyFeeFloor 49)           ;; MUST BE 1
  , "01_elite_index_1_1"      : (ouronet-ns.AQP-DSA.UC_EliteIndex 1 1)              ;; MUST BE 1
  , "01_admission_cap"        : (ouronet-ns.AQP-DSA.URC_AgencyAdmissionCap f sid)   ;; answers (no abort)
  , "01_dilution"             : (ouronet-ns.AQP-DSA.URC_AgencyDilution f sid)       ;; answers (no abort)
  , "01_display_name"         : (ouronet-ns.AQP-DSA.URC_AgencyDisplayName f sid)    ;; answers
    ;;---- TX 06: the NEW TABLE. An abort naming DSA|T|AgencyAdmin means 06 was NOT sent.
    ;;     A missing-table error is NOT catchable, so this would blank every delegated screen.
  , "06_agency_admin_row"     : (ouronet-ns.AQP-DSA.UR_DSA-ADM|Row f sid)           ;; a row, not an abort
    ;;---- TX 07: the REPAIR. Still BAR / 0.0 / 4 means 07 was NOT sent.
  , "07_pool_stamp"           : (ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFvt pool)   ;; MUST BE the vault id
  , "07_pool_floor"           : (ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFloor pool) ;; MUST BE 10000.0
  , "07_pool_operator_set"    : (!= (ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationOperator pool) "|") ;; MUST BE true
  , "07_reuse_index_rows"     : (length (keys ouronet-ns.AQP-DSA.DSA|T|OperatorAgency))           ;; MUST BE 5 (was 4)
  , "07_operator_has_agency"  : (ouronet-ns.AQP-DSA.URC_DsaOperatorHasAgency f
                                  (ouronet-ns.AQP-DSA.UR_DSA-AGN|Operator f sid))                 ;; MUST BE true
    ;;---- the cascade: O-UI-FIFTEEN must still read after AQP-DSA dropped DsaV8.
  , "05_appread_still_binds"  : (ouronet-ns.O-UI-FIFTEEN.URC_15|EffectiveCapture f sid)           ;; answers, not an abort
  }
)
