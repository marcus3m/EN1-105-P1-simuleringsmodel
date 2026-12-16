%% Lav_figurer_og_tabeller.m
% Laver rapportens figurer og LaTeX-tabeller ud fra resultaterne i workspace.
% Kør Analyser_resultater.m først.
%   Afsnit 3.3: Rapportfigurer/OD/ (t_tb og SG mod OD for faste invertere)
%   Afsnit 3.5: fig_3_5_SG_mod_paneler, fig_3_5_ttb_heatmap, fig_3_5_pareto_investering
%               og Resultater/investeringstrin_fuld.tex
%   Afsnit 3.6: fig_3_6_ttb_heatmap og Resultater/aarligt_forbrug.tex

%% Indstillinger
figMappe = 'Rapportfigurer';
odMappe  = fullfile(figMappe, 'OD');
resMappe = 'Resultater';
if ~exist(odMappe, 'dir'), mkdir(odMappe); end
if ~exist(resMappe, 'dir'), mkdir(resMappe); end

E_modul   = 5;                          % kWh pr. batterimodul
husstande = unique(T.Husstand)';
N_PV_v    = unique(T.N_PV)';
N_bat_v   = unique(T.N_bat)';
yB        = N_bat_v * E_modul;          % batterikapacitet [kWh]
fOko      = [0.47 0.67 0.19];           % grøn: økonomisk optimum
tekstOko  = 'Økonomisk optimum (korteste t_{tb})';
% Farver for batteri 0-30 kWh i Pareto-figuren (Okabe-Ito, let at skelne, også for farveblinde)
bFarver = [0 0 0; 0 0.447 0.698; 0.902 0.624 0; 0 0.620 0.451; ...
           0.800 0.475 0.655; 0.835 0.369 0; 0.337 0.706 0.914];

%% LaTeX-tabeller
skrivTrinTabel(It, fullfile(resMappe, 'investeringstrin_fuld.tex'), basisNiveau);
skrivForbrugTabel(Ft, fullfile(resMappe, 'aarligt_forbrug.tex'), hForbrug);

%% Afsnit 3.3: t_tb og SG mod OD for en fast inverter, én kurve pr. husstand
% Antallet af paneler varieres. Anlæg over producentens grænse vises også,
% og grænsen er markeret med en prikket linje.
% Kolonner: inverter [kW], antal batterimoduler, størrelse, filnavn (som i rapporten)
fig33 = {6, 0, 'ttb', 'Tilbagebetallingstid Inv=6kW; Bat=0kWh';
         6, 1, 'ttb', 'Tilbagebetallingstid Inv=6kW; Bat=5kWh';
         3, 0, 'ttb', 'Tilbagebetallingstid Inv=3kW; Bat=0kWh';
         6, 0, 'SG',  'Selvforsysningsgrad Inv=6kW; Bat=0kWh';
         6, 1, 'SG',  'Selvforsysningsgrad Inv=6kW; Bat=5kWh'};
hFarver = [0.12 0.35 0.52; 0.93 0.49 0.19; 0.13 0.45 0.13; 0.06 0.62 0.85];
hStreg  = {'-', '-', '-', '--'};       % husstand 4 stiplet, da den ofte ligger oven på husstand 3
B33 = T_alle(T_alle.Niveau == basisNiveau & T_alle.N_PV > 0, :);
for f = 1:size(fig33, 1)
    [acKW, nb, stoerrelse, filnavn] = fig33{f, :};
    if nb == 0
        ODgraense = maxPV_streng_kW(streng_AC == acKW) / acKW;
    else
        ODgraense = maxPV_hybrid_kW(hybrid_AC == acKW) / acKW;
    end
    % Halv tekstbredde i rapporten (7,8 cm), så skriften bliver 9 pt
    fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 7.8 7.0]);
    ax = axes(fig, 'FontSize', 9); hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
    for h = husstande
        D = sortrows(B33(B33.Husstand == h & B33.N_bat == nb & B33.Inverter_kW == acKW, :), 'OD');
        if strcmp(stoerrelse, 'ttb')
            D = D(D.Gyldig, :);
            y = D.ttb;
        else
            y = 100 * D.SG;
        end
        plot(ax, D.OD, y, [hStreg{h} 'o'], 'Color', hFarver(h, :), 'MarkerFaceColor', hFarver(h, :), ...
            'MarkerSize', 3, 'LineWidth', 1.1, 'DisplayName', sprintf('Husstand %d', h));
    end
    xline(ax, ODgraense, ':k', 'LineWidth', 1.2, 'DisplayName', 'OD-grænse');
    xlim(ax, [0.5 2.5]);
    xlabel(ax, 'Overdimensioneringsfaktor OD [-]');
    if strcmp(stoerrelse, 'ttb')
        ylim(ax, [9 12]);   yticks(ax, 9:0.5:12);   ylabel(ax, 'Tilbagebetalingstid [år]');
    else
        ylim(ax, [0 100]);  ylabel(ax, 'Selvforsyningsgrad [%]');
    end
    title(ax, sprintf('Inv = %s kW; Bat = %g kWh', strrep(num2str(acKW), '.', ','), nb * E_modul), ...
        'FontSize', 9, 'FontWeight', 'normal');
    lg = legend(ax, 'Location', 'southoutside', 'NumColumns', 3, 'FontSize', 8);
    lg.ItemTokenSize = [12 9];
    gemFig(fig, odMappe, filnavn);
end

%% Afsnit 3.5: SG mod antal paneler, én kurve pr. batteristørrelse (4.000 kWh)
% Hver kombination af paneler og batteri bruger inverteren med kortest t_tb.
Bb  = Best(Best.Niveau == basisNiveau, :);
BbG = Bb(Bb.Gyldig, :);
bMarkoer = {'o', 's', '^', 'd', 'v', '>', 'p'};
sgFarver = [0 0 0; 0 0.45 0.74; 0.30 0.75 0.93; 0.47 0.67 0.19; ...   % sort uden batteri,
            0.93 0.69 0.13; 0.85 0.33 0.10; 0.64 0.08 0.18];          % derefter koldt til varmt
fig = figure('Color', 'w', 'Position', [100 100 1100 800]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for h = husstande
    ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on');
    for j = 1:numel(N_bat_v)
        D = sortrows(Bb(Bb.Husstand == h & Bb.N_bat == N_bat_v(j), :), 'N_PV');
        plot(ax, D.N_PV, 100 * D.SG, ['-' bMarkoer{j}], 'Color', sgFarver(j, :), 'LineWidth', 1.4, ...
            'MarkerIndices', find(mod(D.N_PV, 10) == 5), 'MarkerSize', 6, 'MarkerFaceColor', 'w', ...
            'DisplayName', sprintf('%g kWh', yB(j)));
    end
    ylim(ax, [0 10 * ceil(100 * max(Bb.SG) / 10)]);
    title(ax, sprintf('Husstand %d', h));
    xlabel(ax, 'Antal solcellepaneler');
    ylabel(ax, 'Selvforsyningsgrad [%]');
end
lg = legend(ax); lg.Layout.Tile = 'east'; title(lg, 'Batteri');
gemFig(fig, figMappe, 'fig_3_5_SG_mod_paneler');

%% Afsnit 3.5: heatmap for t_tb med det økonomiske optimum markeret (4.000 kWh)
fig = figure('Color', 'w', 'Position', [100 100 1100 800]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for h = husstande
    ax = nexttile(tl);
    opt = It(It.Husstand == h & It.Ekstra_investering_kr == 0, :);
    hO = tegnHeatmap(ax, BbG(BbG.Husstand == h, :), opt, N_PV_v, N_bat_v, yB, ...
        [9 9.5 10 10.5 11 12 13], [8 14], fOko);
    title(ax, sprintf('Husstand %d', h));
end
cb = colorbar(ax); cb.Layout.Tile = 'east'; cb.Label.String = 'Tilbagebetalingstid [år]';
lg = legend(hO, {tekstOko}, 'Orientation', 'horizontal'); lg.Layout.Tile = 'south';
gemFig(fig, figMappe, 'fig_3_5_ttb_heatmap');

%% Afsnit 3.5: SG mod total investering med Pareto-front og investeringstrin (4.000 kWh)
% Punkterne er alle anlæg, farvet efter batteri. Linjen er Pareto-fronten, dvs.
% de anlæg, hvor intet billigere anlæg har en højere SG. Store punkter med
% sort kant er investeringstrinene fra tabellen, og den største er optimum.
xTot = [0 10 * ceil(max(BbG.Ki) / 1e4)];
fig = figure('Color', 'w', 'Position', [100 100 1100 800]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for h = husstande
    ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
    D = BbG(BbG.Husstand == h, :);
    for j = 1:numel(N_bat_v)
        Dj = D(D.N_bat == N_bat_v(j), :);
        scatter(ax, Dj.Ki / 1000, 100 * Dj.SG, 10, bFarver(j, :), 'filled');
    end
    F = paretoFront(D);
    hF = plot(ax, F.Ki / 1000, 100 * F.SG, '-', 'Color', [0.2 0.2 0.2], 'LineWidth', 1.3);

    % Investeringstrinene. Teksten står til venstre for punkterne, hvor der er plads.
    Dt = sortrows(It(It.Husstand == h, :), 'Ekstra_investering_kr');
    yForrige = -Inf;
    for j = 1:height(Dt)
        x = Dt.Ki(j) / 1000;  y = 100 * Dt.SG(j);  X = Dt.Ekstra_investering_kr(j);
        fT = bFarver(N_bat_v == Dt.N_bat(j), :);
        if X == 0
            plot(ax, x, y, 'o', 'MarkerSize', 13, 'MarkerFaceColor', fT, 'MarkerEdgeColor', 'k', 'LineWidth', 2);
            text(ax, x - 9, y, {'Økonomisk', 'optimum'}, 'HorizontalAlignment', 'right', ...
                'VerticalAlignment', 'middle', 'FontSize', 9, 'FontWeight', 'bold');
        else
            plot(ax, x, y, 'o', 'MarkerSize', 8, 'MarkerFaceColor', fT, 'MarkerEdgeColor', 'k', 'LineWidth', 1.3);
        end
        if X > 0       % over optimum: skråt op til venstre, skubbet så teksterne ikke overlapper
            yT = max(y + 4, yForrige + 4.5); yForrige = yT;
            text(ax, x - 2, yT, sprintf('+%d', X / 1000), 'HorizontalAlignment', 'right', ...
                'FontSize', 9, 'FontWeight', 'bold');
        elseif X < 0   % under optimum: vandret til venstre
            text(ax, x - 7, y, sprintf('%d', X / 1000), 'HorizontalAlignment', 'right', ...
                'VerticalAlignment', 'middle', 'FontSize', 9, 'FontWeight', 'bold');
        end
    end
    xlim(ax, xTot); ylim(ax, [0 100]);
    title(ax, sprintf('Husstand %d', h));
    xlabel(ax, 'Total investering [1.000 DKK]');
    ylabel(ax, 'Selvforsyningsgrad [%]');
end
% Forklaring: én farve pr. batteri, Pareto-front, investeringstrin og optimum
hLeg = gobjects(1, numel(N_bat_v));
for j = 1:numel(N_bat_v)
    hLeg(j) = scatter(ax, NaN, NaN, 40, bFarver(j, :), 'filled');
end
hT = plot(ax, NaN, NaN, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'MarkerSize', 8, 'LineWidth', 1.3);
hO = plot(ax, NaN, NaN, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'MarkerSize', 13, 'LineWidth', 2);
bTekst = arrayfun(@(e) sprintf('%g kWh', e), yB, 'UniformOutput', false);
lg = legend([hLeg hF hT hO], [bTekst, {'Pareto-front', 'Investeringstrin [1.000 DKK]', tekstOko}], ...
    'Orientation', 'horizontal', 'NumColumns', 5);
title(lg, 'Farve = batterikapacitet', 'FontWeight', 'normal');
lg.Layout.Tile = 'south';
gemFig(fig, figMappe, 'fig_3_5_pareto_investering');

%% Afsnit 3.6: heatmap for t_tb for husstand hForbrug, ét felt pr. årligt forbrug
fig = figure('Color', 'w', 'Position', [100 100 1100 800]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for L = niveauerForbrug
    ax = nexttile(tl);
    D = BestG(BestG.Niveau == L & BestG.Husstand == hForbrug, :);
    hO = tegnHeatmap(ax, D, Ft(Ft.Niveau == L, :), N_PV_v, N_bat_v, yB, ...
        [7.5 8 9 10 11 12 13 14], [7 16], fOko);
    title(ax, sprintf('%s kWh/år', tusind(L)));
end
cb = colorbar(ax); cb.Layout.Tile = 'east'; cb.Label.String = 'Tilbagebetalingstid [år]';
lg = legend(hO, {tekstOko}, 'Orientation', 'horizontal'); lg.Layout.Tile = 'south';
gemFig(fig, figMappe, 'fig_3_6_ttb_heatmap');

fprintf('Færdig. Figurer i "%s", LaTeX-tabeller i "%s".\n', figMappe, resMappe);

%% ---------------- Hjælpefunktioner ----------------

function hO = tegnHeatmap(ax, D, opt, N_PV_v, N_bat_v, yB, konturer, farveskala, fOko)
    % t_tb for alle kombinationer af paneler (x) og batteri (y) med konturlinjer.
    % Det økonomiske optimum (opt) markeres med en grøn firkant.
    hold(ax, 'on');
    M = nan(numel(N_bat_v), numel(N_PV_v));
    for r = 1:height(D)
        M(N_bat_v == D.N_bat(r), N_PV_v == D.N_PV(r)) = D.ttb(r);
    end
    imagesc(ax, N_PV_v, yB, M, 'AlphaData', ~isnan(M));
    [C, hc] = contour(ax, N_PV_v, yB, M, konturer, 'LineColor', 'k', 'LineWidth', 0.8);
    clabel(C, hc, 'FontSize', 8, 'LabelSpacing', 300);
    hO = plot(ax, opt.N_PV, opt.Batteri_kWh, 's', 'MarkerSize', 10, 'MarkerFaceColor', fOko, 'MarkerEdgeColor', 'k');
    axis(ax, 'xy'); axis(ax, 'tight'); box(ax, 'on');
    caxis(ax, farveskala);
    colormap(ax, flipud(parula));      % kort t_tb = gul, lang t_tb = blå
    yticks(ax, yB);
    xlabel(ax, 'Antal solcellepaneler');
    ylabel(ax, 'Batterikapacitet [kWh]');
end

function F = paretoFront(D)
    % Anlæggene, hvor intet billigere (eller lige så dyrt) anlæg har en højere SG
    D = sortrows(D, {'Ki', 'SG'}, {'ascend', 'descend'});
    F = D(D.SG > [-Inf; cummax(D.SG(1:end-1))], :);
end

function skrivTrinTabel(R, fil, niveau)
    % Tabellen med investeringstrinene i afsnit 3.5
    fid = fopen(fil, 'w', 'n', 'UTF-8');
    fprintf(fid, '%% Lavet af Lav_figurer_og_tabeller.m\n');
    fprintf(fid, '\\begin{table}[H]\n    \\centering\n    \\footnotesize\n    \\setlength{\\tabcolsep}{3pt}\n');
    fprintf(fid, '    \\begin{tabular}{lcccccccccc}\n        \\toprule\n');
    fprintf(fid, ['        \\textbf{Husstand} & \\textbf{Ekstra inv.} & \\textbf{Paneler} & \\textbf{Batteri} & ' ...
                  '\\textbf{Inverter} & \\textbf{OD} & \\textbf{SG} & \\textbf{SVG} & \\textbf{Besparelse} & $\\boldsymbol{t_{tb}}$ & \\textbf{Investering} \\\\\n']);
    fprintf(fid, '        & [DKK] & [stk. (kWp)] & [kWh] & [kW] &  & [\\%%] & [\\%%] & [DKK/år] & [år] & [DKK] \\\\\n');
    for h = unique(R.Husstand)'
        fprintf(fid, '        \\midrule\n');
        Rh = sortrows(R(R.Husstand == h, :), 'Ekstra_investering_kr');
        for j = 1:height(Rh)
            if j == 1, hTxt = num2str(h); else, hTxt = ''; end
            X = Rh.Ekstra_investering_kr(j);
            if X == 0, inv = '0 (optimum)'; elseif X > 0, inv = ['+' tusind(X)]; else, inv = ['$-$' tusind(-X)]; end
            fprintf(fid, '        %s & %s & %d (%s) & %g & %s & %s & %s & %s & %s & %s & %s \\\\\n', hTxt, inv, ...
                Rh.N_PV(j), komma(Rh.kWp(j), 2), Rh.Batteri_kWh(j), komma(Rh.Inverter_kW(j)), ...
                komma(Rh.OD(j), 2), komma(100 * Rh.SG(j), 1), komma(100 * Rh.SVG(j), 1), ...
                tusind(round(Rh.B(j))), komma(Rh.ttb(j), 1), tusind(round(Rh.Ki(j))));
        end
    end
    fprintf(fid, '        \\bottomrule\n    \\end{tabular}\n');
    fprintf(fid, ['    \\caption{Det anlæg, der giver den højeste selvforsyningsgrad, når investeringen højst ' ...
                  'er det angivne beløb større eller mindre end i det økonomiske optimum, ved et ' ...
                  'årligt forbrug på %s kWh.}\n'], tusind(niveau));
    fprintf(fid, '    \\label{tab:investeringstrin_fuld}\n\\end{table}\n');
    fclose(fid);
end

function skrivForbrugTabel(R, fil, h)
    % Tabellen med det økonomiske optimum ved forskelligt årligt forbrug i afsnit 3.6
    R = sortrows(R, 'Niveau');
    fid = fopen(fil, 'w', 'n', 'UTF-8');
    fprintf(fid, '%% Lavet af Lav_figurer_og_tabeller.m\n');
    fprintf(fid, '\\begin{table}[H]\n    \\centering\n    \\small\n');
    fprintf(fid, '    \\begin{tabular}{lcccccccc}\n        \\toprule\n');
    fprintf(fid, ['        \\textbf{Forbrug} & \\textbf{Paneler} & \\textbf{Batteri} & \\textbf{Inverter} & ' ...
                  '\\textbf{OD} & \\textbf{SG} & \\textbf{SVG} & \\textbf{Besparelse} & $\\boldsymbol{t_{tb}}$ \\\\\n']);
    fprintf(fid, '        {[kWh/år]} & [stk. (kWp)] & [kWh] & [kW] &  & [\\%%] & [\\%%] & [DKK/år] & [år] \\\\\n');
    fprintf(fid, '        \\midrule\n');
    for j = 1:height(R)
        fprintf(fid, '        %s & %d (%s) & %g & %s & %s & %s & %s & %s & %s \\\\\n', tusind(R.Niveau(j)), ...
            R.N_PV(j), komma(R.kWp(j), 2), R.Batteri_kWh(j), komma(R.Inverter_kW(j)), komma(R.OD(j), 2), ...
            komma(100 * R.SG(j), 1), komma(100 * R.SVG(j), 1), tusind(round(R.B(j))), komma(R.ttb(j), 1));
    end
    fprintf(fid, '        \\bottomrule\n    \\end{tabular}\n');
    fprintf(fid, '    \\caption{Det økonomiske optimum for husstand %d ved forskellige årlige forbrug.}\n', h);
    fprintf(fid, '    \\label{tab:aarligt_forbrug}\n\\end{table}\n');
    fclose(fid);
end

function s = komma(x, n)
    % Tal med decimalkomma. Uden n: så få decimaler som muligt (3,6 eller 6)
    if nargin < 2, s = num2str(x); else, s = sprintf(['%.' num2str(n) 'f'], x); end
    s = strrep(s, '.', ',');
end

function s = tusind(x)
    % 168000 -> '168.000'
    s = sprintf('%d', abs(x));
    for p = numel(s) - 3:-3:1
        s = [s(1:p) '.' s(p + 1:end)];
    end
    if x < 0, s = ['-' s]; end
end

function gemFig(fig, mappe, navn)
    exportgraphics(fig, fullfile(mappe, [navn '.png']), 'Resolution', 300);
    close(fig);
end
