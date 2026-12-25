# Tables, per module

**Mode: `upgrade`.** 268 tables are defined across the modules in this plan.

`(create-table X)` **fails if X already exists**, and which tables exist is a property of the chain that this repository cannot determine (see the note at the top of `REPL/tools/_deploybundle.py`). So ask the chain.

## Probe: paste this as ONE read-only transaction

It returns a row per table that exists and errors on the first that does not, so run it in chunks, or wrap each in `(try "MISSING" (describe-table ...))` if your pipeline allows.

```pact
;; 0_Stoa/unity/01_UNITY.pact
(try "MISSING coin-table" (let ((x (describe-table coin-table))) "coin-table"))
(try "MISSING LocalSupply" (let ((x (describe-table LocalSupply))) "LocalSupply"))
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING UNITY|SealTable" (let ((x (describe-table UNITY|SealTable))) "UNITY|SealTable"))
(try "MISSING UNITY|FreeMove" (let ((x (describe-table UNITY|FreeMove))) "UNITY|FreeMove"))
(try "MISSING UNITY|CriticalIMP" (let ((x (describe-table UNITY|CriticalIMP))) "UNITY|CriticalIMP"))
(try "MISSING UNITY|FeeTally" (let ((x (describe-table UNITY|FeeTally))) "UNITY|FeeTally"))
(try "MISSING UVV|Vault" (let ((x (describe-table UVV|Vault))) "UVV|Vault"))
(try "MISSING UVV|VaultUser" (let ((x (describe-table UVV|VaultUser))) "UVV|VaultUser"))
(try "MISSING UVV|Epoch" (let ((x (describe-table UVV|Epoch))) "UVV|Epoch"))
(try "MISSING UVV|Dalos" (let ((x (describe-table UVV|Dalos))) "UVV|Dalos"))
;; 1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DALOS|PropertiesTable" (let ((x (describe-table DALOS|PropertiesTable))) "DALOS|PropertiesTable"))
(try "MISSING DALOS|GasManagementTable" (let ((x (describe-table DALOS|GasManagementTable))) "DALOS|GasManagementTable"))
(try "MISSING DALOS|PricesTable" (let ((x (describe-table DALOS|PricesTable))) "DALOS|PricesTable"))
(try "MISSING DALOS|AccountTable" (let ((x (describe-table DALOS|AccountTable))) "DALOS|AccountTable"))
(try "MISSING DALOS|KadenaLedger" (let ((x (describe-table DALOS|KadenaLedger))) "DALOS|KadenaLedger"))
;; 1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/04_BRD.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING BRD|BrandingTable" (let ((x (describe-table BRD|BrandingTable))) "BRD|BrandingTable"))
;; 1_SOVEREIGN/STAGE_01/2_Core/05_DPTF.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DPTF|EliteIdSetTable" (let ((x (describe-table DPTF|EliteIdSetTable))) "DPTF|EliteIdSetTable"))
(try "MISSING DPTF|PropertiesTable" (let ((x (describe-table DPTF|PropertiesTable))) "DPTF|PropertiesTable"))
(try "MISSING DPTF|BalanceTable" (let ((x (describe-table DPTF|BalanceTable))) "DPTF|BalanceTable"))
(try "MISSING DPTF|RoleTable" (let ((x (describe-table DPTF|RoleTable))) "DPTF|RoleTable"))
;; 1_SOVEREIGN/STAGE_01/2_Core/06_DPOF.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DPOF|T|Properties" (let ((x (describe-table DPOF|T|Properties))) "DPOF|T|Properties"))
(try "MISSING DPOF|T|Nonces" (let ((x (describe-table DPOF|T|Nonces))) "DPOF|T|Nonces"))
(try "MISSING DPOF|T|VerumRoles" (let ((x (describe-table DPOF|T|VerumRoles))) "DPOF|T|VerumRoles"))
(try "MISSING DPOF|T|AccountRoles" (let ((x (describe-table DPOF|T|AccountRoles))) "DPOF|T|AccountRoles"))
;; 1_SOVEREIGN/STAGE_01/2_Core/07_ELITE.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING ELITE|T|Orchestration" (let ((x (describe-table ELITE|T|Orchestration))) "ELITE|T|Orchestration"))
;; 1_SOVEREIGN/STAGE_01/2_Core/08_ATS.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING ATS|Pairs" (let ((x (describe-table ATS|Pairs))) "ATS|Pairs"))
(try "MISSING ATS|Ledger" (let ((x (describe-table ATS|Ledger))) "ATS|Ledger"))
;; 1_SOVEREIGN/STAGE_01/2_Core/09_TFT.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/10_ATSU.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/13_OUROBOROS.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/14_SWPT.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING SWPT|Graph" (let ((x (describe-table SWPT|Graph))) "SWPT|Graph"))
(try "MISSING SWPT|PathCache" (let ((x (describe-table SWPT|PathCache))) "SWPT|PathCache"))
(try "MISSING SWPT|TopologyVersion" (let ((x (describe-table SWPT|TopologyVersion))) "SWPT|TopologyVersion"))
;; 1_SOVEREIGN/STAGE_01/2_Core/15_SWP.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING SWP|Properties" (let ((x (describe-table SWP|Properties))) "SWP|Properties"))
(try "MISSING SWP|Asymmetry" (let ((x (describe-table SWP|Asymmetry))) "SWP|Asymmetry"))
(try "MISSING SWP|Pairs" (let ((x (describe-table SWP|Pairs))) "SWP|Pairs"))
(try "MISSING SWP|Pools" (let ((x (describe-table SWP|Pools))) "SWP|Pools"))
(try "MISSING SWP|LP" (let ((x (describe-table SWP|LP))) "SWP|LP"))
;; 1_SOVEREIGN/STAGE_01/2_Core/16_SWPI.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/17_SWPL.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/18_SWPLC.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/19_SWPU.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/20_MTX-SWP.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/2_Core/21_CODEX.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING CODEX|T|Identities" (let ((x (describe-table CODEX|T|Identities))) "CODEX|T|Identities"))
(try "MISSING CODEX|T|ArweaveTracker" (let ((x (describe-table CODEX|T|ArweaveTracker))) "CODEX|T|ArweaveTracker"))
(try "MISSING CODEX|T|StoicTags" (let ((x (describe-table CODEX|T|StoicTags))) "CODEX|T|StoicTags"))
(try "MISSING CODEX|T|StoicTagsByAccount" (let ((x (describe-table CODEX|T|StoicTagsByAccount))) "CODEX|T|StoicTagsByAccount"))
;; 1_SOVEREIGN/STAGE_01/2_Core/22_PYTHIA.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING PYTHIA|T|ApiKeys" (let ((x (describe-table PYTHIA|T|ApiKeys))) "PYTHIA|T|ApiKeys"))
(try "MISSING PYTHIA|T|Config" (let ((x (describe-table PYTHIA|T|Config))) "PYTHIA|T|Config"))
(try "MISSING PYTHIA|T|DualLinks" (let ((x (describe-table PYTHIA|T|DualLinks))) "PYTHIA|T|DualLinks"))
(try "MISSING PYTHIA|T|Revocation" (let ((x (describe-table PYTHIA|T|Revocation))) "PYTHIA|T|Revocation"))
(try "MISSING PYTHIA|T|PythDaily" (let ((x (describe-table PYTHIA|T|PythDaily))) "PYTHIA|T|PythDaily"))
(try "MISSING PYTHIA|T|PythTotal" (let ((x (describe-table PYTHIA|T|PythTotal))) "PYTHIA|T|PythTotal"))
;; 1_SOVEREIGN/STAGE_01/3_Talos/01_TS01-A.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/3_Talos/06_TS01-C4.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_01/3_Talos/05_TS01-P.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 2_CITIZEN/1_AOZ/01_AOZ+.pact
(try "MISSING AOZ|T|AssetCounter" (let ((x (describe-table AOZ|T|AssetCounter))) "AOZ|T|AssetCounter"))
(try "MISSING AOZ|T|PrimalTrueFungibles" (let ((x (describe-table AOZ|T|PrimalTrueFungibles))) "AOZ|T|PrimalTrueFungibles"))
(try "MISSING AOZ|T|PrimalOrtoFungibles" (let ((x (describe-table AOZ|T|PrimalOrtoFungibles))) "AOZ|T|PrimalOrtoFungibles"))
(try "MISSING AOZ|T|AutostakePairs" (let ((x (describe-table AOZ|T|AutostakePairs))) "AOZ|T|AutostakePairs"))
(try "MISSING AOZ|T|TrueFungibles" (let ((x (describe-table AOZ|T|TrueFungibles))) "AOZ|T|TrueFungibles"))
(try "MISSING AOZ|T|OrtoFungibles" (let ((x (describe-table AOZ|T|OrtoFungibles))) "AOZ|T|OrtoFungibles"))
(try "MISSING AOZ|T|SemiFungibles" (let ((x (describe-table AOZ|T|SemiFungibles))) "AOZ|T|SemiFungibles"))
(try "MISSING AOZ|T|NonFungibles" (let ((x (describe-table AOZ|T|NonFungibles))) "AOZ|T|NonFungibles"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/01_DPDC-UDC.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/02_DPDC.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DPSF|T|Properties" (let ((x (describe-table DPSF|T|Properties))) "DPSF|T|Properties"))
(try "MISSING DPSF|T|Nonces" (let ((x (describe-table DPSF|T|Nonces))) "DPSF|T|Nonces"))
(try "MISSING DPSF|T|VerumRoles" (let ((x (describe-table DPSF|T|VerumRoles))) "DPSF|T|VerumRoles"))
(try "MISSING DPSF|T|Account" (let ((x (describe-table DPSF|T|Account))) "DPSF|T|Account"))
(try "MISSING DPSF|T|AccountSupplies" (let ((x (describe-table DPSF|T|AccountSupplies))) "DPSF|T|AccountSupplies"))
(try "MISSING DPNF|T|Properties" (let ((x (describe-table DPNF|T|Properties))) "DPNF|T|Properties"))
(try "MISSING DPNF|T|Nonces" (let ((x (describe-table DPNF|T|Nonces))) "DPNF|T|Nonces"))
(try "MISSING DPNF|T|VerumRoles" (let ((x (describe-table DPNF|T|VerumRoles))) "DPNF|T|VerumRoles"))
(try "MISSING DPNF|T|Account" (let ((x (describe-table DPNF|T|Account))) "DPNF|T|Account"))
(try "MISSING DPNF|T|AccountSupplies" (let ((x (describe-table DPNF|T|AccountSupplies))) "DPNF|T|AccountSupplies"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/04_DPDC-I.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/05_DPDC-R.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/06_DPDC-MNG.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/07_DPDC-T.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/08_DPDC-S.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DPSF|SetsTable" (let ((x (describe-table DPSF|SetsTable))) "DPSF|SetsTable"))
(try "MISSING DPNF|SetsTable" (let ((x (describe-table DPNF|SetsTable))) "DPNF|SetsTable"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/09_DPDC-F.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/10_DPDC-N.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/11_EQUITY+.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DEMIPAD|T|Ledger" (let ((x (describe-table DEMIPAD|T|Ledger))) "DEMIPAD|T|Ledger"))
(try "MISSING DEMIPAD|T|Properties" (let ((x (describe-table DEMIPAD|T|Properties))) "DEMIPAD|T|Properties"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/01_ANK.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING ANK|T|Anchor" (let ((x (describe-table ANK|T|Anchor))) "ANK|T|Anchor"))
(try "MISSING ANK|T|BoostClass" (let ((x (describe-table ANK|T|BoostClass))) "ANK|T|BoostClass"))
(try "MISSING ANK|T|AssetAnchors" (let ((x (describe-table ANK|T|AssetAnchors))) "ANK|T|AssetAnchors"))
(try "MISSING ANK|T|BoostClassScoreLinks" (let ((x (describe-table ANK|T|BoostClassScoreLinks))) "ANK|T|BoostClassScoreLinks"))
(try "MISSING ANK|T|Anchors" (let ((x (describe-table ANK|T|Anchors))) "ANK|T|Anchors"))
(try "MISSING ANK|T|UserBoost" (let ((x (describe-table ANK|T|UserBoost))) "ANK|T|UserBoost"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING SCR|T|Score" (let ((x (describe-table SCR|T|Score))) "SCR|T|Score"))
(try "MISSING SCR|T|UserScore" (let ((x (describe-table SCR|T|UserScore))) "SCR|T|UserScore"))
(try "MISSING SCR|T|SleepStake" (let ((x (describe-table SCR|T|SleepStake))) "SCR|T|SleepStake"))
(try "MISSING SCR|T|SF|Score" (let ((x (describe-table SCR|T|SF|Score))) "SCR|T|SF|Score"))
(try "MISSING SCR|T|NF|TraitScore" (let ((x (describe-table SCR|T|NF|TraitScore))) "SCR|T|NF|TraitScore"))
(try "MISSING SCR|T|NF|ClassScore" (let ((x (describe-table SCR|T|NF|ClassScore))) "SCR|T|NF|ClassScore"))
(try "MISSING SCR|T|SF|DefRevision" (let ((x (describe-table SCR|T|SF|DefRevision))) "SCR|T|SF|DefRevision"))
(try "MISSING SCR|T|NF|DefRevision" (let ((x (describe-table SCR|T|NF|DefRevision))) "SCR|T|NF|DefRevision"))
(try "MISSING SCR|T|NF|TraitKeys" (let ((x (describe-table SCR|T|NF|TraitKeys))) "SCR|T|NF|TraitKeys"))
(try "MISSING SCR|T|Triplet" (let ((x (describe-table SCR|T|Triplet))) "SCR|T|Triplet"))
(try "MISSING SCR|T|ScoreEntityModel" (let ((x (describe-table SCR|T|ScoreEntityModel))) "SCR|T|ScoreEntityModel"))
(try "MISSING SCR|T|DebAllocation" (let ((x (describe-table SCR|T|DebAllocation))) "SCR|T|DebAllocation"))
(try "MISSING SCR|T|BoostAllocation" (let ((x (describe-table SCR|T|BoostAllocation))) "SCR|T|BoostAllocation"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING AQP|T|Pool" (let ((x (describe-table AQP|T|Pool))) "AQP|T|Pool"))
(try "MISSING AQP|T|DPTFTracker" (let ((x (describe-table AQP|T|DPTFTracker))) "AQP|T|DPTFTracker"))
(try "MISSING AQP|T|DPOFTracker" (let ((x (describe-table AQP|T|DPOFTracker))) "AQP|T|DPOFTracker"))
(try "MISSING AQP|T|DPSFTracker" (let ((x (describe-table AQP|T|DPSFTracker))) "AQP|T|DPSFTracker"))
(try "MISSING AQP|T|DPNFTracker" (let ((x (describe-table AQP|T|DPNFTracker))) "AQP|T|DPNFTracker"))
(try "MISSING AQP|T|BenDptfTotal" (let ((x (describe-table AQP|T|BenDptfTotal))) "AQP|T|BenDptfTotal"))
(try "MISSING AQP|T|BenDpsfNonceTotal" (let ((x (describe-table AQP|T|BenDpsfNonceTotal))) "AQP|T|BenDpsfNonceTotal"))
(try "MISSING AQP|T|BenDpnfNonceTotal" (let ((x (describe-table AQP|T|BenDpnfNonceTotal))) "AQP|T|BenDpnfNonceTotal"))
(try "MISSING AQP|T|BenDpsfAnkMeta" (let ((x (describe-table AQP|T|BenDpsfAnkMeta))) "AQP|T|BenDpsfAnkMeta"))
(try "MISSING AQP|T|BenDpnfAnkMeta" (let ((x (describe-table AQP|T|BenDpnfAnkMeta))) "AQP|T|BenDpnfAnkMeta"))
(try "MISSING AQP|T|UserOccupancy" (let ((x (describe-table AQP|T|UserOccupancy))) "AQP|T|UserOccupancy"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DOM|T|Epoch" (let ((x (describe-table DOM|T|Epoch))) "DOM|T|Epoch"))
(try "MISSING DOM|T|Mint" (let ((x (describe-table DOM|T|Mint))) "DOM|T|Mint"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING FVT|T|RPS|Global" (let ((x (describe-table FVT|T|RPS|Global))) "FVT|T|RPS|Global"))
(try "MISSING FVT|T|RPS|Lanes" (let ((x (describe-table FVT|T|RPS|Lanes))) "FVT|T|RPS|Lanes"))
(try "MISSING FVT|T|ScoreEntities" (let ((x (describe-table FVT|T|ScoreEntities))) "FVT|T|ScoreEntities"))
(try "MISSING FVT|T|RPS|Member" (let ((x (describe-table FVT|T|RPS|Member))) "FVT|T|RPS|Member"))
(try "MISSING FVT|T|RPS|User" (let ((x (describe-table FVT|T|RPS|User))) "FVT|T|RPS|User"))
(try "MISSING FVT|T|RPS|LegWeight" (let ((x (describe-table FVT|T|RPS|LegWeight))) "FVT|T|RPS|LegWeight"))
(try "MISSING FVT|T|RPS|Stream" (let ((x (describe-table FVT|T|RPS|Stream))) "FVT|T|RPS|Stream"))
(try "MISSING FVT|T|MemberUserWeight" (let ((x (describe-table FVT|T|MemberUserWeight))) "FVT|T|MemberUserWeight"))
(try "MISSING FVT|T|MemberVault" (let ((x (describe-table FVT|T|MemberVault))) "FVT|T|MemberVault"))
(try "MISSING FVT|T|ForcedFixCount" (let ((x (describe-table FVT|T|ForcedFixCount))) "FVT|T|ForcedFixCount"))
(try "MISSING FVT|T|RewardAggregate" (let ((x (describe-table FVT|T|RewardAggregate))) "FVT|T|RewardAggregate"))
(try "MISSING FVT|T|ScoreEntityLink" (let ((x (describe-table FVT|T|ScoreEntityLink))) "FVT|T|ScoreEntityLink"))
(try "MISSING FVT|T|MultipletFamily" (let ((x (describe-table FVT|T|MultipletFamily))) "FVT|T|MultipletFamily"))
(try "MISSING FVT|T|UserPresence" (let ((x (describe-table FVT|T|UserPresence))) "FVT|T|UserPresence"))
(try "MISSING FVT|T|AgencyFee" (let ((x (describe-table FVT|T|AgencyFee))) "FVT|T|AgencyFee"))
(try "MISSING FVT|T|QualitySplit" (let ((x (describe-table FVT|T|QualitySplit))) "FVT|T|QualitySplit"))
(try "MISSING FVT|T|DsaOracleConfig" (let ((x (describe-table FVT|T|DsaOracleConfig))) "FVT|T|DsaOracleConfig"))
(try "MISSING FVT|T|MemberCounts" (let ((x (describe-table FVT|T|MemberCounts))) "FVT|T|MemberCounts"))
(try "MISSING FVT|T|FarmTemplate" (let ((x (describe-table FVT|T|FarmTemplate))) "FVT|T|FarmTemplate"))
(try "MISSING FVT|T|PendingMember" (let ((x (describe-table FVT|T|PendingMember))) "FVT|T|PendingMember"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING FVT|T" (let ((x (describe-table FVT|T))) "FVT|T"))
(try "MISSING FVT|T|VacateFreeze" (let ((x (describe-table FVT|T|VacateFreeze))) "FVT|T|VacateFreeze"))
(try "MISSING FVT|T|SweepProgress" (let ((x (describe-table FVT|T|SweepProgress))) "FVT|T|SweepProgress"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING DSA|T|Template" (let ((x (describe-table DSA|T|Template))) "DSA|T|Template"))
(try "MISSING DSA|T|Agency" (let ((x (describe-table DSA|T|Agency))) "DSA|T|Agency"))
(try "MISSING DSA|T|OracleAuth" (let ((x (describe-table DSA|T|OracleAuth))) "DSA|T|OracleAuth"))
(try "MISSING DSA|T|OperatorAgency" (let ((x (describe-table DSA|T|OperatorAgency))) "DSA|T|OperatorAgency"))
(try "MISSING DSA|T|AgencyAdmin" (let ((x (describe-table DSA|T|AgencyAdmin))) "DSA|T|AgencyAdmin"))
;; 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/3_Talos/01_TS02-C1.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/3_Talos/02_TS02-C2.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/3_Talos/06_TS02-C4.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 2_CITIZEN/7_Launchpad/1_Spark/01_Spark.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING SPARK|T|Properties" (let ((x (describe-table SPARK|T|Properties))) "SPARK|T|Properties"))
;; 2_CITIZEN/7_Launchpad/2_Snakes/02_Snakes.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING SNAKES|T|Properties" (let ((x (describe-table SNAKES|T|Properties))) "SNAKES|T|Properties"))
;; 2_CITIZEN/7_Launchpad/3_Custodians/03_Custodians.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING CUSTODIANS|T|Properties" (let ((x (describe-table CUSTODIANS|T|Properties))) "CUSTODIANS|T|Properties"))
;; 2_CITIZEN/7_Launchpad/4_StoicPay/04_STOICPAY.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING KPAY|T|Properties" (let ((x (describe-table KPAY|T|Properties))) "KPAY|T|Properties"))
;; 2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING STOAICO|T|User" (let ((x (describe-table STOAICO|T|User))) "STOAICO|T|User"))
(try "MISSING STOAICO|T|General" (let ((x (describe-table STOAICO|T|General))) "STOAICO|T|General"))
;; 2_CITIZEN/7_Launchpad/99_TS02-CPAD.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
;; 2_CITIZEN/Stage_Z/03_DSP+.pact
(try "MISSING P|T" (let ((x (describe-table P|T))) "P|T"))
(try "MISSING P|MT" (let ((x (describe-table P|MT))) "P|MT"))
(try "MISSING OuroEmission" (let ((x (describe-table OuroEmission))) "OuroEmission"))
(try "MISSING OuroEmission|Cursor" (let ((x (describe-table OuroEmission|Cursor))) "OuroEmission|Cursor"))
(try "MISSING IgnisDistribution" (let ((x (describe-table IgnisDistribution))) "IgnisDistribution"))
(try "MISSING IgnisDistribution|Cursor" (let ((x (describe-table IgnisDistribution|Cursor))) "IgnisDistribution|Cursor"))
(try "MISSING IgnisDistribution|Config" (let ((x (describe-table IgnisDistribution|Config))) "IgnisDistribution|Config"))
(try "MISSING VestaForge|Config" (let ((x (describe-table VestaForge|Config))) "VestaForge|Config"))
(try "MISSING VestaForge|Ledger" (let ((x (describe-table VestaForge|Ledger))) "VestaForge|Ledger"))
(try "MISSING VestaEmission" (let ((x (describe-table VestaEmission))) "VestaEmission"))
(try "MISSING VestaEmission|Cursor" (let ((x (describe-table VestaEmission|Cursor))) "VestaEmission|Cursor"))
```

## Inventory

| module | tables |
|---|---|
| `04_StoaPolicyV1.pact` | *none* |
| `05_StoaAccountReaderV1.pact` | *none* |
| `01_UnityMakerV2.pact` | *none* |
| `02_UnityVestaVaultV1.pact` | *none* |
| `03_UnityWrapV1.pact` | *none* |
| `01_UNITY.pact` | `coin-table`, `LocalSupply`, `P|T`, `P|MT`, `UNITY|SealTable`, `UNITY|FreeMove`, `UNITY|CriticalIMP`, `UNITY|FeeTally`, `UVV|Vault`, `UVV|VaultUser`, `UVV|Epoch`, `UVV|Dalos` |
| `01_U_CT.pact` | *none* |
| `02_U_G.pact` | *none* |
| `03_U_ST.pact` | *none* |
| `04_U_RS.pact` | *none* |
| `05_U_LST.pact` | *none* |
| `06_U_INT.pact` | *none* |
| `07_U_DEC.pact` | *none* |
| `08_U_DALOS.pact` | *none* |
| `09_U_ATS.pact` | *none* |
| `10_U_DPTF.pact` | *none* |
| `11_U_VST.pact` | *none* |
| `12_U_SWP.pact` | *none* |
| `13_U_BFS.pact` | *none* |
| `01_DALOS.pact` | `P|T`, `P|MT`, `DALOS|PropertiesTable`, `DALOS|GasManagementTable`, `DALOS|PricesTable`, `DALOS|AccountTable`, `DALOS|KadenaLedger` |
| `02_IGNIS.pact` | `P|T`, `P|MT` |
| `04_BRD.pact` | `P|T`, `P|MT`, `BRD|BrandingTable` |
| `05_DPTF.pact` | `P|T`, `P|MT`, `DPTF|EliteIdSetTable`, `DPTF|PropertiesTable`, `DPTF|BalanceTable`, `DPTF|RoleTable` |
| `06_DPOF.pact` | `P|T`, `P|MT`, `DPOF|T|Properties`, `DPOF|T|Nonces`, `DPOF|T|VerumRoles`, `DPOF|T|AccountRoles` |
| `07_ELITE.pact` | `P|T`, `P|MT`, `ELITE|T|Orchestration` |
| `08_ATS.pact` | `P|T`, `P|MT`, `ATS|Pairs`, `ATS|Ledger` |
| `09_TFT.pact` | `P|T`, `P|MT` |
| `10_ATSU.pact` | `P|T`, `P|MT` |
| `11_VST.pact` | `P|T`, `P|MT` |
| `12_LIQUID.pact` | `P|T`, `P|MT` |
| `13_OUROBOROS.pact` | `P|T`, `P|MT` |
| `14_SWPT.pact` | `P|T`, `P|MT`, `SWPT|Graph`, `SWPT|PathCache`, `SWPT|TopologyVersion` |
| `15_SWP.pact` | `P|T`, `P|MT`, `SWP|Properties`, `SWP|Asymmetry`, `SWP|Pairs`, `SWP|Pools`, `SWP|LP` |
| `16_SWPI.pact` | `P|T`, `P|MT` |
| `17_SWPL.pact` | `P|T`, `P|MT` |
| `18_SWPLC.pact` | `P|T`, `P|MT` |
| `19_SWPU.pact` | `P|T`, `P|MT` |
| `20_MTX-SWP.pact` | `P|T`, `P|MT` |
| `21_CODEX.pact` | `P|T`, `P|MT`, `CODEX|T|Identities`, `CODEX|T|ArweaveTracker`, `CODEX|T|StoicTags`, `CODEX|T|StoicTagsByAccount` |
| `22_PYTHIA.pact` | `P|T`, `P|MT`, `PYTHIA|T|ApiKeys`, `PYTHIA|T|Config`, `PYTHIA|T|DualLinks`, `PYTHIA|T|Revocation`, `PYTHIA|T|PythDaily`, `PYTHIA|T|PythTotal` |
| `01_TS01-A.pact` | `P|T`, `P|MT` |
| `02_TS01-C1.pact` | `P|T`, `P|MT` |
| `03_TS01-C2.pact` | `P|T`, `P|MT` |
| `04_TS01-C3.pact` | `P|T`, `P|MT` |
| `06_TS01-C4.pact` | `P|T`, `P|MT` |
| `05_TS01-P.pact` | `P|T`, `P|MT` |
| `01_INFO-ZERO.pact` | *none* |
| `02_INFO-ONE+.pact` | *none* |
| `01_AOZ+.pact` | `AOZ|T|AssetCounter`, `AOZ|T|PrimalTrueFungibles`, `AOZ|T|PrimalOrtoFungibles`, `AOZ|T|AutostakePairs`, `AOZ|T|TrueFungibles`, `AOZ|T|OrtoFungibles`, `AOZ|T|SemiFungibles`, `AOZ|T|NonFungibles` |
| `01_DPDC-UDC.pact` | `P|T`, `P|MT` |
| `02_DPDC.pact` | `P|T`, `P|MT`, `DPSF|T|Properties`, `DPSF|T|Nonces`, `DPSF|T|VerumRoles`, `DPSF|T|Account`, `DPSF|T|AccountSupplies`, `DPNF|T|Properties`, `DPNF|T|Nonces`, `DPNF|T|VerumRoles`, `DPNF|T|Account`, `DPNF|T|AccountSupplies` |
| `03_DPDC-C.pact` | `P|T`, `P|MT` |
| `04_DPDC-I.pact` | `P|T`, `P|MT` |
| `05_DPDC-R.pact` | `P|T`, `P|MT` |
| `06_DPDC-MNG.pact` | `P|T`, `P|MT` |
| `07_DPDC-T.pact` | `P|T`, `P|MT` |
| `08_DPDC-S.pact` | `P|T`, `P|MT`, `DPSF|SetsTable`, `DPNF|SetsTable` |
| `09_DPDC-F.pact` | `P|T`, `P|MT` |
| `10_DPDC-N.pact` | `P|T`, `P|MT` |
| `11_EQUITY+.pact` | `P|T`, `P|MT` |
| `00_Demipad.pact` | `P|T`, `P|MT`, `DEMIPAD|T|Ledger`, `DEMIPAD|T|Properties` |
| `00_AQP-SCHEMAS.pact` | *none* |
| `01_ANK.pact` | `P|T`, `P|MT`, `ANK|T|Anchor`, `ANK|T|BoostClass`, `ANK|T|AssetAnchors`, `ANK|T|BoostClassScoreLinks`, `ANK|T|Anchors`, `ANK|T|UserBoost` |
| `02_SCORE.pact` | `P|T`, `P|MT`, `SCR|T|Score`, `SCR|T|UserScore`, `SCR|T|SleepStake`, `SCR|T|SF|Score`, `SCR|T|NF|TraitScore`, `SCR|T|NF|ClassScore`, `SCR|T|SF|DefRevision`, `SCR|T|NF|DefRevision`, `SCR|T|NF|TraitKeys`, `SCR|T|Triplet`, `SCR|T|ScoreEntityModel`, `SCR|T|DebAllocation`, `SCR|T|BoostAllocation` |
| `03_AQP.pact` | `P|T`, `P|MT`, `AQP|T|Pool`, `AQP|T|DPTFTracker`, `AQP|T|DPOFTracker`, `AQP|T|DPSFTracker`, `AQP|T|DPNFTracker`, `AQP|T|BenDptfTotal`, `AQP|T|BenDpsfNonceTotal`, `AQP|T|BenDpnfNonceTotal`, `AQP|T|BenDpsfAnkMeta`, `AQP|T|BenDpnfAnkMeta`, `AQP|T|UserOccupancy` |
| `03b_DOM.pact` | `P|T`, `P|MT`, `DOM|T|Epoch`, `DOM|T|Mint` |
| `04_RPS.pact` | `P|T`, `P|MT`, `FVT|T|RPS|Global`, `FVT|T|RPS|Lanes`, `FVT|T|ScoreEntities`, `FVT|T|RPS|Member`, `FVT|T|RPS|User`, `FVT|T|RPS|LegWeight`, `FVT|T|RPS|Stream`, `FVT|T|MemberUserWeight`, `FVT|T|MemberVault`, `FVT|T|ForcedFixCount`, `FVT|T|RewardAggregate`, `FVT|T|ScoreEntityLink`, `FVT|T|MultipletFamily`, `FVT|T|UserPresence`, `FVT|T|AgencyFee`, `FVT|T|QualitySplit`, `FVT|T|DsaOracleConfig`, `FVT|T|MemberCounts`, `FVT|T|FarmTemplate`, `FVT|T|PendingMember` |
| `04b_RPSC.pact` | *none* |
| `05_FVT.pact` | `P|T`, `P|MT`, `FVT|T`, `FVT|T|VacateFreeze`, `FVT|T|SweepProgress` |
| `05b_STAKE.pact` | `P|T`, `P|MT` |
| `06_VCT.pact` | `P|T`, `P|MT` |
| `07_MTX-AQP.pact` | `P|T`, `P|MT` |
| `08_DSA.pact` | `P|T`, `P|MT`, `DSA|T|Template`, `DSA|T|Agency`, `DSA|T|OracleAuth`, `DSA|T|OperatorAgency`, `DSA|T|AgencyAdmin` |
| `08b_EVCT.pact` | `P|T`, `P|MT` |
| `01_TS02-C1.pact` | `P|T`, `P|MT` |
| `02_TS02-C2.pact` | `P|T`, `P|MT` |
| `04_TS02-C3.pact` | `P|T`, `P|MT` |
| `09_AQP-INFO.pact` | *none* |
| `06_TS02-C4.pact` | `P|T`, `P|MT` |
| `05_TS02-DPAD.pact` | `P|T`, `P|MT` |
| `01_Spark.pact` | `P|T`, `P|MT`, `SPARK|T|Properties` |
| `02_Snakes.pact` | `P|T`, `P|MT`, `SNAKES|T|Properties` |
| `03_Custodians.pact` | `P|T`, `P|MT`, `CUSTODIANS|T|Properties` |
| `04_STOICPAY.pact` | `P|T`, `P|MT`, `KPAY|T|Properties` |
| `05_STOAICO.pact` | `P|T`, `P|MT`, `STOAICO|T|User`, `STOAICO|T|General` |
| `99_TS02-CPAD.pact` | `P|T`, `P|MT` |
| `01_INFO-TWO.pact` | *none* |
| `02_KBunnies.pact` | *none* |
| `04_AQP-BOOT.pact` | *none* |
| `03_DSP+.pact` | `P|T`, `P|MT`, `OuroEmission`, `OuroEmission|Cursor`, `IgnisDistribution`, `IgnisDistribution|Cursor`, `IgnisDistribution|Config`, `VestaForge|Config`, `VestaForge|Ledger`, `VestaEmission`, `VestaEmission|Cursor` |
