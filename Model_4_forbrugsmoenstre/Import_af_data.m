%%\ Import af spotprisdata
% Filen findes relativt til projektmappen og er derfor
modelFolder = fileparts(which('Overordnetmodel_Master'));
filename = fullfile(modelFolder,...
    '..',...
    'Data',...
    'Elpriser',...
    'Elpriser_2025_timebaseret.xlsx');
TT = readtable(filename); %[output:4d4a12f3]

%Spotprisen laves til en 8760x1 vektor
SpotPris = TT.DayAheadAuction_DK2_;

%Omregning fra EUR/MWh til DKK/kWh (Antager valutakursen 1 EUR = 7,46 DKK)
SpotPris = SpotPris .* (7.46/1000);

%Tidsvektoren defineres
t = (1:8760)';

%Tidsserie med spotpris og en t-værdi til hver pris defineres:
SpotPris_ts = timeseries(SpotPris, t);
clear("filename")
clear("TT")
clear("SpotPris")
%%
%%\ 1 Import af forbrugsdata
filnummer = 10;
% Filen findes relativt til projektmappen og er derfor
modelFolder = fileparts(which('Overordnetmodel_Master'));
filename = fullfile(modelFolder,...
    '..',...
    'Data', ...
    'Forbrug', ...
    string(filnummer) + '.xlsx');
TT = readtable(filename); %[output:366884e2]

% Forbrugsdata laves til en 35040x1 vektor (forbrugsdata er for hvert kvarter)
Forbrug15min = TT.ActiveEnergyConsumed;

%Konvertering til timedata kommer herunder
% Opdel kvartersdata i grupper af 4 målinger (1 time)
ForbrugMatrix = reshape(Forbrug15min, 4, []);

% Summer de 4 kvarterer i hver time
ForbrugTime = sum(ForbrugMatrix, 1);

% Omdan til kolonnevektor
ForbrugTime = ForbrugTime';

Faktor = 1.2446;

ForbrugTime = ForbrugTime .* Faktor;

%Tidsvektoren defineres
t = (1:8760)';

%Tidsserie med spotpris og en t-værdi til hver pris defineres:
ForbrugTime_ts1 = timeseries(ForbrugTime, t);
clear("ForbrugTime")
clear("ForbrugMatrix")
clear("Forbrug15min")
clear("TT")
clear("filename")
%%
%%\ 2 Import af forbrugsdata
filnummer = 9;
% Filen findes relativt til projektmappen og er derfor
modelFolder = fileparts(which('Overordnetmodel_Master'));
filename = fullfile(modelFolder,...
    '..',...
    'Data', ...
    'Forbrug', ...
    string(filnummer) + '.xlsx');
TT = readtable(filename); %[output:18a30b58]

% Forbrugsdata laves til en 35040x1 vektor (forbrugsdata er for hvert kvarter)
Forbrug15min = TT.ActiveEnergyConsumed;

%Konvertering til timedata kommer herunder
% Opdel kvartersdata i grupper af 4 målinger (1 time)
ForbrugMatrix = reshape(Forbrug15min, 4, []);

% Summer de 4 kvarterer i hver time
ForbrugTime = sum(ForbrugMatrix, 1);

% Omdan til kolonnevektor
ForbrugTime = ForbrugTime';

Faktor = 1.3518;

ForbrugTime = ForbrugTime .* Faktor;

%Tidsvektoren defineres
t = (1:8760)';

%Tidsserie med spotpris og en t-værdi til hver pris defineres:
ForbrugTime_ts2 = timeseries(ForbrugTime, t);
clear("ForbrugTime")
clear("ForbrugMatrix")
clear("Forbrug15min")
clear("TT")
clear("filename")
%%
%%\ 3 Import af forbrugsdata
filnummer = 7;
% Filen findes relativt til projektmappen og er derfor
modelFolder = fileparts(which('Overordnetmodel_Master'));
filename = fullfile(modelFolder,...
    '..',...
    'Data', ...
    'Forbrug', ...
    string(filnummer) + '.xlsx');
TT = readtable(filename); %[output:4be7ba32]

% Forbrugsdata laves til en 35040x1 vektor (forbrugsdata er for hvert kvarter)
Forbrug15min = TT.ActiveEnergyConsumed;

%Konvertering til timedata kommer herunder
% Opdel kvartersdata i grupper af 4 målinger (1 time)
ForbrugMatrix = reshape(Forbrug15min, 4, []);

% Summer de 4 kvarterer i hver time
ForbrugTime = sum(ForbrugMatrix, 1);

% Omdan til kolonnevektor
ForbrugTime = ForbrugTime';

Faktor = 1.4346;

ForbrugTime = ForbrugTime .* Faktor;

%Tidsvektoren defineres
t = (1:8760)';

%Tidsserie med spotpris og en t-værdi til hver pris defineres:
ForbrugTime_ts3 = timeseries(ForbrugTime, t);
clear("ForbrugTime")
clear("ForbrugMatrix")
clear("Forbrug15min")
clear("TT")
clear("filename")
%%
%%\ 4 Import af forbrugsdata
filnummer = 7;
% Filen findes relativt til projektmappen og er derfor
modelFolder = fileparts(which('Overordnetmodel_Master'));
filename = fullfile(modelFolder,...
    '..',...
    'Data', ...
    'Forbrug', ...
    string(filnummer) + '.xlsx');
TT = readtable(filename); %[output:4d1f0976]

% Forbrugsdata laves til en 35040x1 vektor (forbrugsdata er for hvert kvarter)
Forbrug15min = TT.ActiveEnergyConsumed;

%Konvertering til timedata kommer herunder
% Opdel kvartersdata i grupper af 4 målinger (1 time)
ForbrugMatrix = reshape(Forbrug15min, 4, []);

% Summer de 4 kvarterer i hver time
ForbrugTime = sum(ForbrugMatrix, 1);

% Omdan til kolonnevektor
ForbrugTime = ForbrugTime';

Faktor = 1.4346;

ForbrugTime = ForbrugTime .* Faktor;

%%\ Simulering af elbil-opladning
LadeEffekt = 1.96;   % kWh pr. time under opladning
LadeTimer  = 4;      % opladning mellem 00:00 og 04:00 (7,84 kWh pr. nat)

% Timeindeks 1..8760 -> time på dagen (0..23)
TimeP_Dagen = mod((0:numel(ForbrugTime)-1)', 24);

% 1,96 kWh i hver af timerne 00-01, 01-02, 02-03 og 03-04
Ladning = zeros(size(ForbrugTime));
Ladning(TimeP_Dagen < LadeTimer) = LadeEffekt;

ForbrugTime = ForbrugTime + Ladning;

%Tidsvektoren defineres
t = (1:8760)';

%Tidsserie med spotpris og en t-værdi til hver pris defineres:
ForbrugTime_ts4 = timeseries(ForbrugTime, t);
clear("ForbrugTime")
clear("ForbrugMatrix")
clear("Forbrug15min")
clear("TT")
clear("filename")
%%
%Import af PVGIS data
% Filen findes relativt til projektmappen og er derfor
modelFolder = fileparts(which('Overordnetmodel_Master'));
filename = fullfile(modelFolder,...
    '..',...
    'Data',...
    'pvgis',...
    'PVGIS_2023_angle_35_aspect_0.xlsx');
T = readtable(filename); %[output:440bfef5]

%Kolonnerne laves om til 8760x1 vektorer, dataene i tabelles laves om til værdier (double format) i stedet for tekst (da excel ikke kunne formatere det ordentligt)
G     = str2double(T.G_i_);
T2m   = str2double(T.T2m);
WS10m = str2double(T.WS10m);

%Tidsvektoren defineres
t = (1:8760)';

%Tidsserie med de forskellige variable og en t-værdi til hver værdi defineres:
G_ts = timeseries(G, t);
T2m_ts = timeseries(T2m, t);
WS10m_ts = timeseries(WS10m, t);
clear("filename")
clear("T")
clear("G")
clear("T2m")
clear("WS10m")
clear("t")

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":40}
%---
%[output:4d4a12f3]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
%[output:366884e2]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
%[output:18a30b58]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
%[output:4be7ba32]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
%[output:4d1f0976]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
%[output:440bfef5]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
