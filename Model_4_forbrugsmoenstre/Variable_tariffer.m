%%\ OPRET TARIFVEKTOR TIL SIMULINK
% Målet er at lave en vektor med 8760 tarifværdier.
% Hver værdi svarer til én time i året.
%
% Tarifværdien afhænger af:
%   1) Årstiden (sommer eller vinter)
%   2) Tidspunktet på døgnet (lav-, høj- eller spidslast)
%
% Vektoren kan efterfølgende importeres i Simulink som en timeseries.

%%\ Opret en tidsakse for hele året
% Her oprettes 8760 tidspunkter:
%
% Time 1    = 01-01-2025 kl. 00:00
% Time 2    = 01-01-2025 kl. 01:00
% ...
% Time 8760 = 31-12-2025 kl. 23:00
%
% Tidsaksen bruges kun til at bestemme måned og klokkeslæt.
% Den bruges ikke direkte i Simulink-modellen.

Tid = datetime(2025,1,1,0,0,0) + hours(0:8759);

%%\ Definer tarifsatser [kr/kWh]

T_lav = 0.0879;

T_hoj_sommer  = 0.1318;
T_spids_sommer = 0.3426;

T_hoj_vinter  = 0.2636;
T_spids_vinter = 0.7907;

%%\ Opret tom tarifvektor
% Alle værdier sættes først til 0.
% Værdierne overskrives senere i for-løkken.

Tarif = zeros(8760,1);

%%\ Beregn tarif for hver af årets timer

for k = 1:8760

    % Find måneden for time nummer k
    %
    % Eksempler:
    % Januar  -> m = 1
    % April   -> m = 4
    % Juli    -> m = 7
    % December-> m = 12

    m = month(Tid(k));

    % Find klokkeslættet for time nummer k
    %
    % Eksempler:
    % 00:00 -> h = 0
    % 06:00 -> h = 6
    % 17:00 -> h = 17
    % 23:00 -> h = 23

    h = hour(Tid(k));

    %%\ Undersøg om vi er i sommer- eller vinterperioden
    %
    % Sommer = april til september
    % Vinter = oktober til marts

    if m >= 4 && m <= 9

        %%\ SOMMERTARIFFER

        % Lavlast:
        % Kl. 00:00 - 05:59

        if h < 6

            Tarif(k) = T_lav;

        % Højlast:
        % Kl. 06:00 - 16:59

        elseif h < 17

            Tarif(k) = T_hoj_sommer;

        % Spidslast:
        % Kl. 17:00 - 20:59

        elseif h < 21

            Tarif(k) = T_spids_sommer;

        % Højlast:
        % Kl. 21:00 - 23:59

        else

            Tarif(k) = T_hoj_sommer;

        end

    else

        %%\ VINTERTARIFFER

        % Lavlast:
        % Kl. 00:00 - 05:59

        if h < 6

            Tarif(k) = T_lav;

        % Højlast:
        % Kl. 06:00 - 16:59

        elseif h < 17

            Tarif(k) = T_hoj_vinter;

        % Spidslast:
        % Kl. 17:00 - 20:59

        elseif h < 21

            Tarif(k) = T_spids_vinter;

        % Højlast:
        % Kl. 21:00 - 23:59

        else

            Tarif(k) = T_hoj_vinter;

        end

    end

end

%%\ Opret tidsvektor til Simulink
% Simulink kører fra t = 1 til t = 8760.
% Derfor får hver tarifværdi et tilsvarende timenummer.

t = (1:8760)';

%%\ Konverter tarifvektoren til en timeseries
% Timeseries-formatet gør det muligt at bruge dataene
% direkte i en "From Workspace"-blok i Simulink.

Tarif_ts = timeseries(Tarif, t);

%%\ Kontrol af resultat
% Vis de første 24 timer af året.
% Dette gør det let at kontrollere,
% at tarifskiftene sker på de rigtige tidspunkter.

disp(Tarif(1:24)) %[output:113e9f93]

clear("Tid")
clear("Tarif")
clear("t")
clear("T_hoj_vinter")
clear("T_spids_vinter")
clear("T_lav")
clear("h")
clear("T_hoj_sommer")
clear("T_spids_sommer")
clear("k")
clear("m")

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":40}
%---
%[output:113e9f93]
%   data: {"dataType":"text","outputData":{"text":"    0.0879\n    0.0879\n    0.0879\n    0.0879\n    0.0879\n    0.0879\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.2636\n    0.7907\n    0.7907\n    0.7907\n    0.7907\n    0.2636\n    0.2636\n    0.2636\n\n","truncated":false}}
%---
