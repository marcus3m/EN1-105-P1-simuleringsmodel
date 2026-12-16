%% Analyser_resultater.m
% Finder ud fra simuleringsresultater.csv:
%   1) inverteren med kortest t_tb for hver kombination af paneler og batteri
%   2) det økonomiske optimum (kortest t_tb)
%   3) investeringstrinene (højest SG for en given ekstra investering)
% Kør Lav_figurer_og_tabeller.m bagefter.

%% Indstillinger
csvFil          = 'simuleringsresultater.csv';
basisNiveau     = 4000;                                     % årligt forbrug i afsnit 3.5 [kWh]
tabelTrin       = [-20000 -10000 0 10000 20000 30000 40000]; % investeringstrin [DKK]
hForbrug        = 3;                                        % husstanden i afsnit 3.6
niveauerForbrug = [3000 4000 6000 8000];                    % forbrugsniveauer i afsnit 3.6 [kWh]

% Invertere [kW] i samme rækkefølge som i modellen og maks. PV-effekt fra databladene [kW]
streng_AC       = [3 5 6 8 12 20 30];
hybrid_AC       = [3.6 6 10 15 17 20 25 30];
maxPV_streng_kW = [4.5 7.5 9 12 18 30 45];
maxPV_hybrid_kW = [7.2 12 20 30 34 40 50 60];

%% Indlæs resultaterne
T_alle = readtable(csvFil);
% Anlæg uden besparelse har ingen tilbagebetalingstid
T_alle.Gyldig = isfinite(T_alle.ttb) & T_alle.ttb > 0 & T_alle.B > 0;

% Fjern anlæg, hvor kWp er over inverterens maks. PV-effekt (T_alle bruges i afsnit 3.3)
maxPV = zeros(height(T_alle), 1);
s = T_alle.N_bat == 0;
maxPV(s)  = maxPV_streng_kW(T_alle.Inv_nr(s));
maxPV(~s) = maxPV_hybrid_kW(T_alle.Inv_nr(~s));
T = T_alle(T_alle.kWp <= maxPV + 1e-9, :);

%% Årlig produktion pr. kWp (diskussionen)
ePV = median(T.E_PV_kWh(T.N_PV > 0) ./ T.kWp(T.N_PV > 0));
fprintf('Solcelleproduktion: %.0f kWh/kWp/år før inverteren, %.0f efter (97,2 %%)\n\n', ePV, 0.972 * ePV);

%% 1) Inverteren med kortest t_tb for hver kombination af paneler og batteri
score = T.ttb;
score(~T.Gyldig) = Inf;
[~, ord] = sort(score);
Ts = T(ord, :);
[~, ia] = unique(Ts{:, {'Niveau', 'Husstand', 'N_PV', 'N_bat'}}, 'rows', 'stable');
Best  = sortrows(Ts(ia, :), {'Niveau', 'Husstand', 'N_bat', 'N_PV'});
BestG = Best(Best.Gyldig, :);

%% 2) og 3) Økonomisk optimum og investeringstrin ved 4.000 kWh (afsnit 3.5)
It = table();
for h = unique(T.Husstand)'
    D  = BestG(BestG.Niveau == basisNiveau & BestG.Husstand == h, :);
    It = [It; investeringsTrin(D, tabelTrin)]; %#ok<AGROW>
end

%% Økonomisk optimum for husstand 3 ved hvert forbrug (afsnit 3.6)
Ft = table();
for L = niveauerForbrug
    D  = BestG(BestG.Niveau == L & BestG.Husstand == hForbrug, :);
    Ft = [Ft; investeringsTrin(D, 0)]; %#ok<AGROW>
end

%% Vis tabellerne
kolonner = {'Niveau', 'Husstand', 'Ekstra_investering_kr', 'N_PV', 'kWp', 'Batteri_kWh', ...
            'Inverter_kW', 'OD', 'SG', 'SVG', 'B', 'ttb', 'Ki'};
disp('Investeringstrin ved 4.000 kWh (afsnit 3.5):'); disp(It(:, kolonner));
disp('Økonomisk optimum ved forskelligt årligt forbrug (afsnit 3.6):'); disp(Ft(:, kolonner));

%% Funktion
function R = investeringsTrin(D, trin)
    % For hvert trin X: anlægget med højest SG, når investeringen højst er X DKK
    % større end i det økonomiske optimum. X = 0 er det økonomiske optimum.
    [~, iOko] = min(D.ttb);
    oko = D(iOko, :);
    R = table();
    for X = trin
        if X == 0
            d = oko;
        else
            K = D(D.Ki <= oko.Ki + X + 1e-6, :);
            if X > 0, K = K(K.SG >= oko.SG - 1e-12, :); end
            if isempty(K), continue; end
            K = sortrows(K, {'SG', 'ttb'}, {'descend', 'ascend'});
            d = K(1, :);
        end
        d.Ekstra_investering_kr = X;
        R = [R; d]; %#ok<AGROW>
    end
end
