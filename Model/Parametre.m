dt = 1; % h
%%
%%Solceller
N_PV = 8;
P_max = 460; % W
Temperaturkoefficient = -0.0029;
%Solcellens temperatur
NOCT = 45;
NOCT_justeringsfaktor = 6;
Effektivitet_ved_STC = 0.2300;
Soltransmittans_absorptans_produktet = 0.9;
Vindhastighed_justerings_faktor = 0.51;
%%
%%% Elregning
%Faste tariffer
Elafgift_til_staten = 0.72;
Elselskab_transport_og_handelsomkostninger = 0.097;
Systemtarif_og_nettarif = 0.115;
%%Abonnement
Energinet_abonnement = 187;
Elselskab_abonnement_maanedlig = 29;
%N1 Abonnement
Netselskab_abonnement_forbruger = 337.47;
Netselskab_abonnement_egenproducent = 359.45;
%Salgstariffer
Elselskab_balancetarif = 0;
Netselskab_indfoedningstarif = 0.0112;
Energinet_balance_tarif = 0.0053;
Energinet_indfoedningstarif = 0.0050;
%%
%%\ Batteri
N_bat = 1;
E_nom_modul = 5; %kWh
DoD_max = 0.9;
C_rate = 0.5;
RTE = 0.96;
%%
%Inverter
Inv_nr = 1;
%%
%%\ Investeringsomkostninger
%Solcellepanel pris
K_PV = 1799;
%Batteripris pr. modul
K_bat = 8999;
%BMSpris
K_BMS = 5199;

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":40}
%---
