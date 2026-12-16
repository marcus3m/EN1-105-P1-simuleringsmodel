%% Koer_simuleringer.m
% Kører modellen for alle kombinationer af paneler, batterimoduler og
% invertere ved fire årlige forbrug og gemmer resultaterne i en CSV-fil.
% Kør Parametre.m, Variable_tariffer.m og Import_af_data.m først.
% Kørsler, der allerede er i CSV-filen, springes over.

%% Indstillinger
mdl    = 'Overordnetmodel_Master';
csvFil = 'simuleringsresultater.csv';

N_PV_liste  = 0:65;      % antal solcellepaneler
N_bat_liste = 0:6;       % antal batterimoduler
P_panel     = 0.460;     % kWp pr. panel
E_modul     = 5;         % kWh pr. batterimodul

% Invertere [kW] i samme rækkefølge som i modellen og maks. PV-effekt fra databladene [kW]
streng_AC       = [3 5 6 8 12 20 30];          % uden batteri
hybrid_AC       = [3.6 6 10 15 17 20 25 30];   % med batteri
maxPV_streng_kW = [4.5 7.5 9 12 18 30 45];
maxPV_hybrid_kW = [7.2 12 20 30 34 40 50 60];

basisNiveau      = 4000;                   % årligt forbrug i Import_af_data.m [kWh]
forbrugsNiveauer = [4000 3000 6000 8000];  % [kWh]
fastRestart      = 'on';

%% Liste over anlæg [N_PV N_bat Inv_nr]
% Kun invertere, hvor anlæggets kWp ikke er over inverterens maks. PV-effekt
anlaeg = zeros(0, 3);
for nb = N_bat_liste
    if nb == 0, maxPV = maxPV_streng_kW; else, maxPV = maxPV_hybrid_kW; end
    for np = N_PV_liste
        invs = find(np * P_panel <= maxPV);
        if np == 0, invs = 1; end
        anlaeg = [anlaeg; repmat([np nb], numel(invs), 1), invs(:)]; %#ok<AGROW>
    end
end

% Til afsnit 3.3: 3 kW og 6 kW strenginverter uden batteri og 6 kW hybridinverter
% med 5 kWh batteri, op til OD = 2,7
ekstra33 = zeros(0, 3);
for k = [0 0 1; 1 3 2]
    nb = k(1); iv = k(2);
    if nb == 0, AC = streng_AC(iv); else, AC = hybrid_AC(iv); end
    np = (1:max(N_PV_liste))';
    np = np(np * P_panel / AC <= 2.7);
    ekstra33 = [ekstra33; np, repmat([nb iv], numel(np), 1)]; %#ok<AGROW>
end

%% Hvad er allerede kørt?
if isfile(csvFil)
    gammel  = readtable(csvFil);
    faerdig = unique(gammel{:, {'Niveau', 'N_PV', 'N_bat', 'Inv_nr'}}, 'rows');
else
    faerdig = zeros(0, 4);
end

%% Kør simuleringerne
forbrug0 = {ForbrugTime_ts1, ForbrugTime_ts2, ForbrugTime_ts3, ForbrugTime_ts4};
load_system(mdl);

for L = forbrugsNiveauer
    % Forbruget skaleres med L / 4.000 (husstand 1-3 får L kWh, husstand 4 har elbilen oveni)
    forbrug = cell(1, 4);
    for h = 1:4
        forbrug{h} = timeseries(forbrug0{h}.Data * L / basisNiveau, forbrug0{h}.Time);
    end

    liste = anlaeg;
    if L == basisNiveau, liste = unique([anlaeg; ekstra33], 'rows'); end
    liste = liste(~ismember([repmat(L, size(liste, 1), 1) liste], faerdig, 'rows'), :);
    fprintf('Niveau %d kWh: %d anlæg mangler\n', L, size(liste, 1));

    % 100 kørsler ad gangen
    for b = 1:100:size(liste, 1)
        idx = b:min(b + 99, size(liste, 1));
        clear in
        for k = 1:numel(idx)
            in(k) = Simulink.SimulationInput(mdl); %#ok<SAGROW>
            in(k) = in(k).setVariable('N_PV',   liste(idx(k), 1));
            in(k) = in(k).setVariable('N_bat',  liste(idx(k), 2));
            in(k) = in(k).setVariable('Inv_nr', liste(idx(k), 3));
            for h = 1:4
                in(k) = in(k).setVariable(sprintf('ForbrugTime_ts%d', h), forbrug{h});
            end
        end
        out = parsim(in, 'UseFastRestart', fastRestart, ...
            'TransferBaseWorkspaceVariables', 'on', 'ShowProgress', 'off');

        R = table();
        for k = 1:numel(idx)
            np = liste(idx(k), 1); nb = liste(idx(k), 2); iv = liste(idx(k), 3);
            if ~isempty(out(k).ErrorMessage)
                warning('N_PV=%d, N_bat=%d, Inv_nr=%d fejlede: %s', np, nb, iv, out(k).ErrorMessage);
                continue
            end
            if nb == 0, AC = streng_AC(iv); typ = "streng"; else, AC = hybrid_AC(iv); typ = "hybrid"; end
            ds  = out(k).logsout;
            if abs(sidste(ds, 'Inv_kW') - AC) > 1e-6
                error('Inverteren i modellen passer ikke med streng_AC/hybrid_AC i scriptet.');
            end
            EPV = sidste(ds, 'E_{PV} akkumuleret');
            for h = 1:4
                n  = num2str(h);
                SG = sidste(ds, ['SG' n]);  ttb = sidste(ds, ['t_{tb}' n]);  B = sidste(ds, ['B' n]);
                R = [R; table(L, h, sum(forbrug{h}.Data), np, np * P_panel, nb, nb * E_modul, ...
                    iv, typ, AC, np * P_panel / AC, SG, sidste(ds, ['SVG' n]), ttb, B, ttb * B, ...
                    sidste(ds, ['K_{n,PV+B}' n]), EPV, 'VariableNames', {'Niveau', 'Husstand', ...
                    'Aarsforbrug_kWh', 'N_PV', 'kWp', 'N_bat', 'Batteri_kWh', 'Inv_nr', 'Inverter_type', ...
                    'Inverter_kW', 'OD', 'SG', 'SVG', 'ttb', 'B', 'Ki', 'K_n_PV_B', 'E_PV_kWh'})]; %#ok<AGROW>
            end
        end

        if isempty(R), continue; end
        % Tjek af forbruget: SVG * E_PV / SG skal give årsforbruget
        ok = R.SG > 0;
        if any(abs(R.SVG(ok) .* R.E_PV_kWh(ok) ./ R.SG(ok) ./ R.Aarsforbrug_kWh(ok) - 1) > 0.01)
            error('Nogle kørsler har brugt forkert forbrug. Sæt fastRestart = ''off'' og kør igen.');
        end

        if isfile(csvFil)
            writetable(R, csvFil, 'WriteMode', 'append', 'WriteVariableNames', false);
        else
            writetable(R, csvFil);
        end
        Simulink.sdi.clear;
        fprintf('  %d af %d kørsler gemt\n', idx(end), size(liste, 1));
    end
end
fprintf('Færdig. Kør Analyser_resultater.m.\n');

%% Funktion
function v = sidste(ds, navn)
    % Sidste værdi af et logget signal
    e = ds.getElement(navn);
    if isa(e, 'Simulink.SimulationData.Dataset'), e = e.getElement(1); end
    v = double(e.Values.Data(end));
end
