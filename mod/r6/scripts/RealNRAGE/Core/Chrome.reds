module RealNRAGE.Core

// "New chrome": the game's own character records per gang, by tier (1 plain ganger .. 4 elite; Tyger Claws also 5)
// and body (female records end in _wa/_wba). Picked from the game's record names by their tier markers
// (grunt1/grunt2, _rare, _elite). The director checks each record exists before using one.
// Data layer: the same lists are written to r6/tweaks/RealNRAGE/chrome.yaml (RealNRAGE.Chrome.<Gang>.T<tier><M|F>), so
// players can edit them; the built-in lists below are the fallback when TweakXL is absent or a list is missing.
public abstract class RNChrome {
  public static func Tier(gang: CName, tier: Int32, female: Bool) -> array<TweakDBID> {
    let data = TweakDBInterface.GetForeignKeyArray(TDBID.Create(RNChrome.DataKey(gang, tier, female)));
    if ArraySize(data) > 0 {
      return data;
    }
    return RNChrome.BuiltIn(gang, tier, female);
  }

  public static func DataKey(gang: CName, tier: Int32, female: Bool) -> String {
    return "RealNRAGE.Chrome." + NameToString(gang) + ".T" + ToString(tier) + (female ? "F" : "M");
  }

  public static func BuiltIn(gang: CName, tier: Int32, female: Bool) -> array<TweakDBID> {
    if Equals(gang, n"TygerClaws") && tier == 1 && !female {
      return [t"Character.lch_tyger_claws_biker1_melee1_baseball_ma", t"Character.lch_tyger_claws_biker1_melee1_tireiron_ma", t"Character.lch_tyger_claws_biker1_ranged1_nue_ma", t"Character.lch_tyger_claws_biker1_ranged1_saratoga_ma"];
    }
    if Equals(gang, n"TygerClaws") && tier == 1 && female {
      return [t"Character.lch_tyger_claws_biker1_ranged1_saratoga_wa", t"Character.lch_tyger_claws_gangster1_ranged1_nue_wa", t"Character.lch_tyger_claws_gangster1_ranged1_copperhead_wa"];
    }
    if Equals(gang, n"TygerClaws") && tier == 2 && !female {
      return [t"Character.jpn_tyger_claws_gangster2_ranged2_shingen_ma", t"Character.jpn_tyger_claws_biker2_ranged2_copperhead_ma", t"Character.jpn_tyger_claws_biker2_melee2_baseball_ma"];
    }
    if Equals(gang, n"TygerClaws") && tier == 2 && female {
      return [t"Character.jpn_tyger_claws_gangster2_ranged2_sidewinder_wa", t"Character.jpn_tyger_claws_biker2_ranged2_copperhead_wa", t"Character.jpn_tyger_claws_gangster2_ranged2_shingen_wa"];
    }
    if Equals(gang, n"TygerClaws") && tier == 3 && !female {
      return [t"Character.jpn_tyger_claws_gangster3_ranged3_sidewinder_ma", t"Character.jpn_tyger_claws_martial_fmelee2_katana_ma_rare"];
    }
    if Equals(gang, n"TygerClaws") && tier == 3 && female {
      return [t"Character.jpn_tyger_claws_biker3_shotgun2_tactician_wa"];
    }
    if Equals(gang, n"TygerClaws") && tier == 4 && !female {
      return [t"Character.jpn_tyger_claws_kunoichi_fmelee3_fists_ma_elite", t"Character.nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite"];
    }
    if Equals(gang, n"TygerClaws") && tier == 4 && female {
      return [t"Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"];
    }
    if Equals(gang, n"TygerClaws") && tier == 5 && !female {
      return [t"Character.jpn_tyger_claws_ozeki_hmelee3_kanabo_mb", t"Character.nid_tyger_claws_biker3_shotgun3_zhuo_ma_elite"];
    }
    if Equals(gang, n"TygerClaws") && tier == 5 && female {
      return [t"Character.jpn_tyger_claws_kunoichi_fmelee3_katana_wa_elite"];
    }
    if Equals(gang, n"Maelstrom") && tier == 1 && !female {
      return [t"Character.kab_maelstrom_grunt1_melee1_knife_ma", t"Character.lch_maelstrom_grunt1_melee1_wrench_ma", t"Character.cpz_maelstrom_grunt1_ranged1_copperhead_ma", t"Character.cpz_maelstrom_grunt1_ranged1_lexington_ma", t"Character.maelstrom_officer_officer_lexington_ma"];
    }
    if Equals(gang, n"Maelstrom") && tier == 1 && female {
      return [t"Character.kab_maelstrom_grunt1_melee1_wrench_wa", t"Character.dtn_maelstrom_grunt1_ranged1_copperhead_wa", t"Character.cpz_maelstrom_grunt1_ranged1_lexington_wa"];
    }
    if Equals(gang, n"Maelstrom") && tier == 2 && !female {
      return [t"Character.lch_maelstrom_fast_sniper2_grad_ma", t"Character.maelstrom_grunt2_melee2_hammer_ma", t"Character.cpz_maelstrom_grunt2_melee2_machete_ma", t"Character.cpz_maelstrom_grunt2_ranged2_ajax_ma", t"Character.lch_maelstrom_grunt2_ranged2_copperhead_ma", t"Character.maelstrom_netrunner_netrunner2_lexington_ma"];
    }
    if Equals(gang, n"Maelstrom") && tier == 2 && female {
      return [t"Character.maelstrom_grunt2_melee2_hammer_wa", t"Character.dtn_maelstrom_grunt2_melee2_machete_wa", t"Character.cpz_maelstrom_grunt2_ranged2_ajax_wa", t"Character.kab_maelstrom_grunt2_ranged2_copperhead_wa"];
    }
    if Equals(gang, n"Maelstrom") && tier == 3 && !female {
      return [t"Character.hil_maelstrom_fast2_fmelee2_knife_ma_rare", t"Character.hil_maelstrom_fast_fmelee2_machete_ma_rare", t"Character.hil_maelstrom_fast_franged2_pulsar_ma_rare", t"Character.maelstrom_strong_gunner2_defender_mb_rare"];
    }
    if Equals(gang, n"Maelstrom") && tier == 4 && female {
      return [t"Character.maelstrom_fast_fmelee3_mantis_wa_elite"];
    }
    if Equals(gang, n"Valentinos") && tier == 1 && !female {
      return [t"Character.gle_valentinos_grunt1_melee1_baseball_ma", t"Character.dtn_valentinos_grunt1_melee1_knife_ma", t"Character.arr_valentinos_grunt1_ranged1_nova_ma", t"Character.dtn_valentinos_grunt1_ranged1_nue_ma"];
    }
    if Equals(gang, n"Valentinos") && tier == 1 && female {
      return [t"Character.gle_valentinos_grunt1_melee1_baseball_wa", t"Character.dtn_valentinos_grunt1_melee1_knife_wa", t"Character.gle_valentinos_grunt1_ranged1_nova_wa", t"Character.arr_valentinos_grunt1_ranged1_nue_wa"];
    }
    if Equals(gang, n"Valentinos") && tier == 2 && !female {
      return [t"Character.arr_valentinos_grunt2_melee2_knife_ma", t"Character.gle_valentinos_grunt2_melee2_machete_ma", t"Character.arr_valentinos_grunt2_ranged2_ajax_ma", t"Character.arr_valentinos_grunt2_ranged2_nue_ma", t"Character.arr_valentinos_grunt2_ranged2_overture_ma"];
    }
    if Equals(gang, n"Valentinos") && tier == 2 && female {
      return [t"Character.arr_valentinos_grunt2_melee2_knife_wa", t"Character.gle_valentinos_grunt2_melee2_machete_wa", t"Character.arr_valentinos_grunt2_ranged2_ajax_wa", t"Character.dtn_valentinos_grunt2_ranged2_nue_wa", t"Character.arr_valentinos_grunt2_ranged2_overture_wa"];
    }
    if Equals(gang, n"Valentinos") && tier == 3 && !female {
      return [t"Character.arr_valentinos_elite2_ranged3_dual_ma_rare", t"Character.gle_valentinos_grunt3_fmelee2_knife_ma_rare", t"Character.gle_valentinos_grunt3_fmelee2_machete_ma_rare", t"Character.gle_valentinos_grunt4_hmelee2_fists_mb_rare", t"Character.gle_valentinos_grunt4_hmelee2_knife_mb_rare", t"Character.dtn_valentinos_strong2_shotgun2_igla_ma_rare"];
    }
    if Equals(gang, n"Valentinos") && tier == 4 && !female {
      return [t"Character.rey_valentinos_elite3_ranged3_dual_ma_elite", t"Character.dtn_valentinos_machete_hmelee3_machete_mb_elite", t"Character.dtn_valentinos_shotgun3_shotgun3_testera_ma_elite"];
    }
    if Equals(gang, n"Valentinos") && tier == 4 && female {
      return [t"Character.gle_valentinos_sniper_sniper3_grad_wa_elite"];
    }
    if Equals(gang, n"SixthStreet") && tier == 1 && !female {
      return [t"Character.arr_sixthstreet_hooligan_melee1_ironpipe_ma", t"Character.arr_sixthstreet_hooligan_melee1_knife_ma", t"Character.arr_sixthstreet_hooligan_ranged1_nova_ma", t"Character.arr_sixthstreet_hooligan_ranged1_saratoga_ma", t"Character.arr_sixthstreet_menace1_shotgun2_igla_ma", t"Character.arr_sixthstreet_menace1_shotgun2_tactician_ma"];
    }
    if Equals(gang, n"SixthStreet") && tier == 1 && female {
      return [t"Character.arr_sixthstreet_hooligan_melee1_ironpipe_wa", t"Character.arr_sixthstreet_hooligan_melee1_knife_wa", t"Character.arr_sixthstreet_hooligan_ranged1_nova_wa", t"Character.arr_sixthstreet_hooligan_ranged1_saratoga_wa"];
    }
    if Equals(gang, n"SixthStreet") && tier == 2 && female {
      return [t"Character.arr_sixthstreet_patrol2_melee2_baseball_wa", t"Character.arr_sixthstreet_patrol2_melee2_baton_wa", t"Character.arr_sixthstreet_patrol2_ranged2_ajax_wa"];
    }
    if Equals(gang, n"SixthStreet") && tier == 3 && !female {
      return [t"Character.arr_sixthstreet_prepers3_grenadier2_nova_ma_rare", t"Character.arr_sixthstreet_prepers3_shotgun3_carnage_ma_rare", t"Character.arr_sixthstreet_sniper2_sniper2_grad_ma_rare", t"Character.arr_sixthstreet_sniper2_sniper2_sor22_ma_rare", t"Character.arr_sixthstreet_veteran3_ranged2_ajax_ma"];
    }
    if Equals(gang, n"SixthStreet") && tier == 3 && female {
      return [t"Character.arr_sixthstreet_menace1_fmelee2_baton_wa_rare", t"Character.gle_sixthstreet_menace1_fshotgun2_tactician_wa_rare"];
    }
    if Equals(gang, n"SixthStreet") && tier == 4 && !female {
      return [t"Character.arr_sixthstreet_patrol2_shotgun3_satara_ma_elite"];
    }
    if Equals(gang, n"Animals") && tier == 1 && !female {
      return [t"Character.animals_bouncer1_melee1_baton_mb", t"Character.animals_bouncer1_melee1_fists_mb", t"Character.animals_bouncer1_ranged1_kenshin_mb", t"Character.animals_bouncer1_ranged1_omaha_mb", t"Character.animals_grunt1_melee1_baseball_mb", t"Character.animals_grunt1_melee1_fists_mb"];
    }
    if Equals(gang, n"Animals") && tier == 2 && !female {
      return [t"Character.animals_bouncer2_melee2_fists_mb", t"Character.animals_bouncer2_ranged2_burya_mb", t"Character.animals_bouncer2_ranged2_omaha_mb", t"Character.animals_grunt2_melee2_hammer_mb", t"Character.animals_grunt2_melee2_machete_mb", t"Character.animals_grunt2_ranged2_overture_mb"];
    }
    if Equals(gang, n"Animals") && tier == 3 && !female {
      return [t"Character.animals_bouncer2_hmelee2_fists_mba_rare", t"Character.animals_bouncer2_hmelee2_hammer_mba_rare", t"Character.animals_elite2_hmelee2_fists_mba_rare", t"Character.animals_elite2_hmelee2_hammer_mba_rare", t"Character.animals_elite2_ranged3_burya_mba_rare", t"Character.animals_grunt3_gunner2_defender_mb_rare"];
    }
    if Equals(gang, n"Animals") && tier == 3 && female {
      return [t"Character.animals_grunt2_hmelee2_fists_wba_rare", t"Character.animals_grunt2_hmelee2_hammer_wba_rare", t"Character.animals_grunt2_shotgun2_igla_wba_rare", t"Character.animals_grunt2_shotgun2_testera_wba_rare"];
    }
    if Equals(gang, n"Animals") && tier == 4 && !female {
      return [t"Character.animals_bouncer3_hmelee3_fists_mba_elite", t"Character.animals_elite3_gunner3_hmg_mba_elite", t"Character.animals_elite3_hmelee3_fists_mba_elite", t"Character.animals_elite3_shotgun3_carnage_mba_elite"];
    }
    if Equals(gang, n"Animals") && tier == 4 && female {
      return [t"Character.animals_elite2_shotgun3_carnage_wba_elite", t"Character.animals_elite2_shotgun3_testera_wba_elite"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 1 && !female {
      return [t"Character.bou_voodooboys_grunt1_ranged2_saratoga_ma", t"Character.bou_voodooboys_grunt1_ranged2_sidewinder_ma", t"Character.bou_voodooboys_grunt1coat_shotgun2_palica_ma"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 1 && female {
      return [t"Character.bou_voodooboys_grunt1_ranged2_saratoga_wa", t"Character.bou_voodooboys_grunt1_ranged2_sidewinder_wa"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 2 && female {
      return [t"Character.bou_voodooboys_grunt2coat_shotgun2_palica_wa"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 3 && !female {
      return [t"Character.bou_voodooboys_grunt1_fmelee2rare_baseball_ma_rare", t"Character.bou_voodooboys_netrunner2_netrunner2_lexington_ma_rare"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 3 && female {
      return [t"Character.bou_voodooboys_netrunner2_netrunner2_lexington_wa_rare"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 4 && !female {
      return [t"Character.bou_voodooboys_grunt3coat_shotgun3_zhuo_ma_elite"];
    }
    if Equals(gang, n"VoodooBoys") && tier == 4 && female {
      return [t"Character.bou_voodooboys_grunt3coat_shotgun3_zhuo_wa_elite", t"Character.bou_voodooboys_netrunner3_netrunner3_quasar_wa_elite"];
    }
    if Equals(gang, n"Scavengers") && tier == 1 && !female {
      return [t"Character.bou_scavenger_grunt1_melee1_fists_ma", t"Character.bou_scavenger_grunt1_melee1_pipewrench_ma", t"Character.bou_scavenger_grunt1_melee1_tireiron_ma", t"Character.bou_scavenger_grunt1_ranged1_nova_ma", t"Character.arr_scavenger_grunt1_ranged1_pulsar_ma", t"Character.arr_scavenger_grunt1_ranged1_slaughtomatic_ma"];
    }
    if Equals(gang, n"Scavengers") && tier == 1 && female {
      return [t"Character.bou_scavenger_grunt1_melee1_fists_wa", t"Character.bou_scavenger_grunt1_melee1_pipewrench_wa", t"Character.bou_scavenger_grunt1_melee1_tireiron_wa", t"Character.arr_scavenger_grunt1_ranged1_nova_wa", t"Character.arr_scavenger_grunt1_ranged1_pulsar_wa", t"Character.bou_scavenger_grunt1_ranged1_slaughtomatic_wa"];
    }
    if Equals(gang, n"Scavengers") && tier == 2 && !female {
      return [t"Character.bou_scavenger_elite2_shotgun_igla_ma", t"Character.bou_scavenger_elite2_shotgun_tactician_ma", t"Character.bou_scavenger_grunt2_melee2_baseball_ma", t"Character.bou_scavenger_grunt2_melee2_knife_ma", t"Character.bou_scavenger_grunt2_melee2_pipewrench_ma", t"Character.arr_scavenger_grunt2_ranged2_copperhead_ma"];
    }
    if Equals(gang, n"Scavengers") && tier == 2 && female {
      return [t"Character.arr_scavenger_grunt2_melee2_knife_wa", t"Character.bou_scavenger_grunt2_melee2_pipewrench_wa", t"Character.arr_scavenger_grunt2_ranged2_copperhead_wa", t"Character.bou_scavenger_grunt2_ranged2_pulsar_wa"];
    }
    if Equals(gang, n"Scavengers") && tier == 3 && !female {
      return [t"Character.bou_scavenger_butcher3_hmelee2_machete_mb_rare", t"Character.bou_scavenger_elite3_sniper2_grad_ma", t"Character.bou_scavenger_fast2_fmelee2rare_knife_ma_rare", t"Character.cvi_scavenger_grunt3_netrunner2_nova_ma_rare", t"Character.bou_scavenger_strong3_gunner2_defender_mb_rare"];
    }
    if Equals(gang, n"Scavengers") && tier == 3 && female {
      return [t"Character.bou_scavenger_netrunner2_netrunner2_nova_wa_rare"];
    }
    if Equals(gang, n"Scavengers") && tier == 4 && female {
      return [t"Character.bou_scavenger_fast3_fmelee3_machete_wa_elite"];
    }
    if Equals(gang, n"TheMox") && tier == 3 && female {
      return [t"Character.the_mox_elite2_fmelee2_knife_wa_rare", t"Character.the_mox_elite2_fmelee2_machete_wa_rare"];
    }
    if Equals(gang, n"TheMox") && tier == 4 && female {
      return [t"Character.the_mox_elite3_fmelee3_mantis_wa_elite"];
    }
    if Equals(gang, n"Wraiths") && tier == 1 && !female {
      return [t"Character.wraiths_grunt1_melee1_ironpipe_ma", t"Character.wraiths_grunt1_melee1_tireiron_ma", t"Character.rcr_wraiths_grunt1_ranged1_nova_ma", t"Character.rcr_wraiths_grunt1_ranged1_pulsar_ma"];
    }
    if Equals(gang, n"Wraiths") && tier == 1 && female {
      return [t"Character.wraiths_grunt1_melee1_ironpipe_wa", t"Character.wraiths_grunt1_melee1_tireiron_wa", t"Character.nid_wraiths_grunt1_ranged1_nova_wa", t"Character.nid_wraiths_grunt1_ranged1_pulsar_wa"];
    }
    if Equals(gang, n"Wraiths") && tier == 2 && !female {
      return [t"Character.nid_wraiths_grunt2_melee2_crowbar_ma", t"Character.nid_wraiths_grunt2_ranged2_copperhead_ma", t"Character.nid_wraiths_grunt2_ranged2_pulsar_ma"];
    }
    if Equals(gang, n"Wraiths") && tier == 2 && female {
      return [t"Character.wraiths_grunt2_melee2_crowbar_wa", t"Character.nid_wraiths_grunt2_ranged2_copperhead_wa", t"Character.wraiths_grunt2_ranged2_pulsar_wa"];
    }
    if Equals(gang, n"Wraiths") && tier == 3 && !female {
      return [t"Character.rcr_wraiths_ghost2_sniper2_achilles_ma_rare", t"Character.wraiths_operator3_shotgun2_crusher_ma_rare"];
    }
    if Equals(gang, n"Wraiths") && tier == 3 && female {
      return [t"Character.wraiths_warrior3_melee3_hammer_wa_rare", t"Character.rcr_wraiths_warrior3_ranged3_quasar_wa_rare"];
    }
    if Equals(gang, n"Wraiths") && tier == 4 && !female {
      return [t"Character.wraiths_prisoner_fmelee3_fists_ma_elite", t"Character.rcr_wraiths_strong_gunner3_hmg_mb_elite", t"Character.rcr_wraiths_strongarms_hmelee3_fists_mb_elite", t"Character.rcr_wraiths_warrior3_shotgun3_palica_ma_elite", t"Character.wraiths_warrior3_shotgun3_satara_ma_elite"];
    }
    if Equals(gang, n"Barghest") && tier == 1 && !female {
      return [t"Character.bou_kurtz_grunt1_ranged1_handgun_ma", t"Character.bou_kurtz_grunt1_ranged1_saratoga_ma", t"Character.bou_kurtz_rifle_flashlight_ma", t"Character.bou_kurtz_soldier1_ranged2_rifle_ma"];
    }
    if Equals(gang, n"Barghest") && tier == 1 && female {
      return [t"Character.bou_kurtz_grunt1_ranged1_handgun_wa", t"Character.bou_kurtz_grunt1_ranged1_saratoga_wa", t"Character.kurtz_soldier1_generic_ranged2_rifle_wa", t"Character.bou_kurtz_soldier1_ranged2_rifle_wa"];
    }
    if Equals(gang, n"Barghest") && tier == 2 && !female {
      return [t"Character.kurtz_rifle_flashlight2_ma", t"Character.kurtz_soldier2_generic_ranged3_rifle_ma", t"Character.kurtz_soldier2_shotgun3_shotgun_ma", t"Character.kurtz_v2_grunt1_ranged1_saratoga_ma"];
    }
    if Equals(gang, n"Barghest") && tier == 2 && female {
      return [t"Character.kurtz_v2_grunt1_ranged1_saratoga_wa"];
    }
    if Equals(gang, n"Barghest") && tier == 3 && !female {
      return [t"Character.bou_kurtz_elite2_shotgun2_shotgun_ma_rare", t"Character.kurtz_martial_fmelee3_fists_ma_rare", t"Character.bou_kurtz_netrunner2_netrunner2_lexington_ma_rare", t"Character.bou_kurtz_recon_sniper2_achilles_ma_rare", t"Character.kurtz_rifle_flashlight3_ma", t"Character.kurtz_soldier2_shotgun2_shotgun_ma_rare"];
    }
    if Equals(gang, n"Barghest") && tier == 3 && female {
      return [t"Character.bou_kurtz_tech_franged2_handgun_wa_rare"];
    }
    if Equals(gang, n"Barghest") && tier == 4 && !female {
      return [t"Character.bou_kurtz_elite3_shotgun3_shotgun_ma_elite", t"Character.kurtz_martial_hmelee3_fists_mb_elite", t"Character.bou_kurtz_strongarms_hmelee3_fists_mb_elite"];
    }
    if Equals(gang, n"Arasaka") && tier == 1 && !female {
      return [t"Character.arasaka_ranger1_melee2_knife_ma", t"Character.arasaka_ranger1_ranged2_masamune_ma", t"Character.arasaka_ranger1_ranged2_shingen_ma", t"Character.arasaka_security1_melee1_baton_ma", t"Character.arasaka_security1_ranged1_kenshin_ma", t"Character.arasaka_security1_ranged1_shingen_ma"];
    }
    if Equals(gang, n"Arasaka") && tier == 1 && female {
      return [t"Character.arasaka_ranger1_ranged2_shingen_wa"];
    }
    if Equals(gang, n"Arasaka") && tier == 2 && !female {
      return [t"Character.arasaka_guard2_melee1_baton_ma", t"Character.arasaka_guard2_ranged1_kenshin_ma", t"Character.arasaka_guard2_ranged1_shingen_ma", t"Character.arasaka_guard2_ranged1_yukimura_ma"];
    }
    if Equals(gang, n"Arasaka") && tier == 2 && female {
      return [t"Character.arasaka_guard2_melee1_baton_wa", t"Character.arasaka_guard2_ranged1_yukimura_wa"];
    }
    if Equals(gang, n"Arasaka") && tier == 3 && !female {
      return [t"Character.arasaka_agent_fmelee2rare_katana_ma_rare", t"Character.arasaka_agent_fmelee2rare_knife_ma_rare", t"Character.arasaka_agent_fshotgun2_tactician_ma_rare", t"Character.arasaka_bodyguard_hmelee2_fists_mb_rare", t"Character.arasaka_bodyguard_ranged3_kenshin_mb_rare", t"Character.arasaka_bodyguard_ranged3_masamune_mb_rare"];
    }
    if Equals(gang, n"Arasaka") && tier == 3 && female {
      return [t"Character.arasaka_agent_fmelee2rare_katana_wa_rare", t"Character.arasaka_agent_fmelee2rare_knife_wa_rare", t"Character.arasaka_agent_franged2_yukimura_wa_rare", t"Character.arasaka_agent_fshotgun2_tactician_wa_rare", t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare"];
    }
    if Equals(gang, n"Arasaka") && tier == 4 && !female {
      return [t"Character.arasaka_cyborg_franged3_shingen_ma_elite", t"Character.arasaka_cyborg_fshotgun3_zhuo_ma_elite", t"Character.arasaka_cyborg_grenadier3_yukimura_ma_elite", t"Character.arasaka_ninja_fmelee3_katana_ma_elite", t"Character.arasaka_ninja_fmelee3_mantis_ma_elite", t"Character.arasaka_sniper_sniper3_ashura_ma_elite"];
    }
    if Equals(gang, n"Arasaka") && tier == 4 && female {
      return [t"Character.arasaka_cyborg_franged3_shingen_wa_elite", t"Character.arasaka_ninja_fmelee3_katana_wa_elite", t"Character.arasaka_ninja_fmelee3_mantis_wa_elite"];
    }
    if Equals(gang, n"Militech") && tier == 1 && !female {
      return [t"Character.militech_officer_officer_omaha_ma", t"Character.militech_ranger1_ranged1_lexington_ma", t"Character.arr_militech_ranger1_ranged1_saratoga_ma"];
    }
    if Equals(gang, n"Militech") && tier == 2 && !female {
      return [t"Character.cpz_militech_ranger2_ranged2_ajax_ma", t"Character.arr_militech_ranger2_ranged2_omaha_ma"];
    }
    if Equals(gang, n"Militech") && tier == 3 && !female {
      return [t"Character.hil_militech_recon_sniper2_achilles_ma_rare", t"Character.dtn_militech_tech_franged2_omaha_ma_rare", t"Character.hil_militech_tech_grenadier2_omaha_ma_rare"];
    }
    if Equals(gang, n"Militech") && tier == 4 && !female {
      return [t"Character.militech_strongarms_hmelee3_fists_mb_elite"];
    }
    if Equals(gang, n"NCPD") && tier == 1 && !female {
      return [t"Character.arr_ncpd_constable_melee1_baton_ma", t"Character.arr_ncpd_constable_ranged1_lexington_ma", t"Character.kab_ncpd_fake_police_ma", t"Character.gle_ncpd_inspector_melee1_baton_ma", t"Character.arr_ncpd_inspector_ranged1_lexington_ma", t"Character.arr_ncpd_investigator_officer_omaha_ma"];
    }
    if Equals(gang, n"NCPD") && tier == 1 && female {
      return [t"Character.arr_ncpd_investigator_officer_omaha_wa"];
    }
    if Equals(gang, n"NCPD") && tier == 2 && !female {
      return [t"Character.ncpd_biker_ranged2_omaha_ma", t"Character.arr_ncpd_police_melee2_baton_ma", t"Character.arr_ncpd_police_ranged2_copperhead_ma", t"Character.arr_ncpd_police_ranged2_lexington_ma", t"Character.arr_ncpd_police_ranged2_saratoga_ma"];
    }
    if Equals(gang, n"NCPD") && tier == 2 && female {
      return [t"Character.jpn_ncpd_police_melee2_baton_wa", t"Character.gle_ncpd_police_ranged2_copperhead_wa", t"Character.jpn_ncpd_police_ranged2_lexington_wa", t"Character.lch_ncpd_police_ranged2_saratoga_wa"];
    }
    if Equals(gang, n"NCPD") && tier == 3 && !female {
      return [t"Character.arr_ncpd_enforcer_shotgun2_tactician_ma_rare", t"Character.arr_ncpd_hwp_gunner2_defender_mb_rare"];
    }
    if Equals(gang, n"NCPD") && tier == 4 && !female {
      return [t"Character.ncpd_police_shotgun3_crusher_mb_elite"];
    }
    return [];
  }

  // Records for a rank: the tier for that rank, or the nearest lower tier above plain gangers that has one.
  // Rank 1 keeps the record he was met with (empty list).
  public static func ForRank(gang: CName, rank: Int32, female: Bool) -> array<TweakDBID> {
    if rank <= 1 {
      return [];
    }
    let t = rank;
    while t >= 2 {
      let list = RNChrome.Tier(gang, t, female);
      if ArraySize(list) > 0 {
        return list;
      }
      t -= 1;
    }
    return [];
  }

  // Plain gangers of his gang and body, for backup. Empty: backup uses the nemesis's own record.
  public static func Backup(gang: CName, female: Bool) -> array<TweakDBID> {
    let list = RNChrome.Tier(gang, 1, female);
    if ArraySize(list) == 0 {
      list = RNChrome.Tier(gang, 1, !female);
    }
    return list;
  }

  // One record that exists in this game version for a generated member of this rank and body
  // (rank 1: a plain ganger). False if the gang has none at all for that body.
  public static func PickRecord(gang: CName, rank: Int32, female: Bool, out id: TweakDBID) -> Bool {
    let list = rank <= 1 ? RNChrome.Tier(gang, 1, female) : RNChrome.ForRank(gang, rank, female);
    // Some gangs have no records for the low tiers (the Mox have none below tier 3): use the lowest tier they have.
    let t = 1;
    while ArraySize(list) == 0 && t <= 5 {
      list = RNChrome.Tier(gang, t, female);
      t += 1;
    }
    let valid: array<TweakDBID>;
    for r in list {
      if IsDefined(TweakDBInterface.GetCharacterRecord(r)) {
        ArrayPush(valid, r);
      }
    }
    if ArraySize(valid) == 0 {
      return false;
    }
    id = valid[RandRange(0, ArraySize(valid))];
    return true;
  }
}
