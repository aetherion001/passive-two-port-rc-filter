%% ECE2108 - Final passive two-port RC filter analysis and CSV generation
% Base MATLAB; no Simulink or toolboxes required.
% Run this script first. It searches candidate designs and writes result CSVs.
% Then run ECE2108_Filter_Plots.m to generate the two figures and PNG files.
% User-supplied design limits: Rs=100 ohm; nominal RL=10 kohm;
% |Vo/Vs| at 1 kHz >= 0.80; |Vo/Vs| at 10 kHz <= 0.25.
% Loads checked: 10 kohm, 5 kohm, and 20 kohm.
% Candidate search uses a preferred-value grid. Robust screening checks
% nominal values and every simultaneous +/-5% tolerance corner across all
% three loads. A separate table varies each component one-at-a-time by +/-5%.
%
% Reference circuits used for the design-revision comparison:
% Design A comparison: R1=100 ohm, C1=470 nF.
% Design B selected: R1=100 ohm, C1=150 nF, R2=100 ohm, C2=150 nF.

clear; clc; close all;
Rs = 100;
RLnom = 10000;
G1min = 0.80;
G10max = 0.25;
f1 = 1000;
f10 = 10000;
loads = [RLnom 5000 20000];

% Preferred-value grid searched by this script.
Rvalues = [100 150 220 330 470 680 1000 1500 2200 3300 4700 ...
           6800 10000 15000 22000 33000 47000];
Cvalues = [1 1.5 2.2 3.3 4.7 6.8 10 15 22 33 47 68 100 150 ...
           220 330 470] * 1e-9;

% Candidate columns: R1 C1 R2 C2 nominalG1k nominalG10k robustFlag
%                    worstMinG1k worstMaxG10k score normalizedMargin
A = []; B = [];

%% Design A: single RC section
for ir = 1:numel(Rvalues)
    for ic = 1:numel(Cvalues)
        v = [Rvalues(ir), Cvalues(ic), NaN, NaN];
        [g1,g10] = gainsAt(v,1,Rs,RLnom,f1,f10);
        if g1 >= G1min && g10 <= G10max
            [ok,minG1,maxG10] = robustCheck(v,1,Rs,loads,G1min,G10max,f1,f10);
            margin = min((minG1-G1min)/G1min, (G10max-maxG10)/G10max);
            A(end+1,:) = [v g1 g10 ok minG1 maxG10 g1-g10 margin]; %#ok<SAGROW>
        end
    end
end

%% Design B: two cascaded RC sections
for i1 = 1:numel(Rvalues)
 for i2 = 1:numel(Cvalues)
  for i3 = 1:numel(Rvalues)
   for i4 = 1:numel(Cvalues)
    v = [Rvalues(i1), Cvalues(i2), Rvalues(i3), Cvalues(i4)];
    [g1,g10] = gainsAt(v,2,Rs,RLnom,f1,f10);
    if g1 >= G1min && g10 <= G10max
        [ok,minG1,maxG10] = robustCheck(v,2,Rs,loads,G1min,G10max,f1,f10);
        margin = min((minG1-G1min)/G1min, (G10max-maxG10)/G10max);
        B(end+1,:) = [v g1 g10 ok minG1 maxG10 g1-g10 margin]; %#ok<SAGROW>
    end
   end
  end
 end
end

names = {'R1_Ohm','C1_F','R2_Ohm','C2_F','NominalG1k','NominalG10k', ...
         'RobustFlag','WorstMinG1k','WorstMaxG10k','GainDifference','NormalizedMargin'};
TA = array2table(A,'VariableNames',names);
TB = array2table(B,'VariableNames',names);
writetable(TA,'DesignA_NominalFeasibleCandidates_Final.csv');
writetable(TB,'DesignB_NominalFeasibleCandidates_Final.csv');
Ar = A(A(:,7)==1,:); Br = B(B(:,7)==1,:);
if ~isempty(Ar), Ar = sortrows(Ar,-11); end
if ~isempty(Br), Br = sortrows(Br,-11); end
if ~isempty(Ar), writetable(array2table(Ar,'VariableNames',names),'DesignA_RobustCandidates_Final.csv'); end
if ~isempty(Br), writetable(array2table(Br,'VariableNames',names),'DesignB_RobustCandidates_Final.csv'); end

fprintf('Nominally feasible candidates: Design A = %d; Design B = %d\n',size(A,1),size(B,1));
fprintf('Robust candidates: Design A = %d; Design B = %d\n',size(Ar,1),size(Br,1));
if isempty(Ar) && isempty(Br)
    error('No robust candidate in search grid; expand Rvalues/Cvalues or review limits.');
elseif isempty(Ar)
    chosen = Br(1,:); design = 2;
elseif isempty(Br)
    chosen = Ar(1,:); design = 1;
elseif Br(1,11) >= Ar(1,11)
    chosen = Br(1,:); design = 2;
else
    chosen = Ar(1,:); design = 1;
end

fprintf('\nSelected design (maximum normalized robust margin):\n');
if design == 1
    fprintf('Design A: R1=%.4g ohm, C1=%.4g F\n',chosen(1),chosen(2));
else
    fprintf('Design B: R1=%.4g ohm, C1=%.4g F, R2=%.4g ohm, C2=%.4g F\n', ...
        chosen(1),chosen(2),chosen(3),chosen(4));
end
fprintf('Nominal |H(1 kHz)| = %.6f; |H(10 kHz)| = %.6f\n',chosen(5),chosen(6));
fprintf('Robust tested minimum |H(1 kHz)| = %.6f\n',chosen(8));
fprintf('Robust tested maximum |H(10 kHz)| = %.6f\n',chosen(9));
fprintf('Normalized robust margin = %.5f\n',chosen(11));

%% Save selected design settings for the separate plotting script
settingsTable = table(design, chosen(1), chosen(2), chosen(3), chosen(4), ...
    Rs, RLnom, G1min, G10max, f1, f10, ...
    'VariableNames', {'DesignCode','R1_Ohm','C1_F','R2_Ohm','C2_F', ...
    'Rs_Ohm','RLnom_Ohm','G1min','G10max','f1_Hz','f10_Hz'});
writetable(settingsTable,'SelectedDesign_Settings_Final.csv');

%% Load table at nominal component values
loadData = zeros(numel(loads),3);
for k = 1:numel(loads)
    [g1,g10] = gainsAt(chosen(1:4),design,Rs,loads(k),f1,f10);
    loadData(k,:) = [loads(k),g1,g10];
end
loadTable = array2table(loadData,'VariableNames',{'Load_Ohm','Gain_1kHz','Gain_10kHz'});
disp(loadTable);
writetable(loadTable,'SelectedDesign_LoadComparison.csv');

%% Assignment's one-component-at-a-time +/-5% sensitivity test
if design == 1
    componentNames = {'R1','C1'}; values = chosen(1:2);
else
    componentNames = {'R1','C1','R2','C2'}; values = chosen(1:4);
end
tolCell = cell(2*numel(values),4); row = 1;
for p = 1:numel(values)
    for multiplier = [0.95 1.05]
        v = chosen(1:4); v(p) = v(p)*multiplier;
        [g1,g10] = gainsAt(v,design,Rs,RLnom,f1,f10);
        tolCell{row,1} = componentNames{p};
        tolCell{row,2} = multiplier;
        tolCell{row,3} = g1;
        tolCell{row,4} = g10;
        row = row + 1;
    end
end
tolTable = cell2table(tolCell,'VariableNames',{'Component','Multiplier','Gain_1kHz','Gain_10kHz'});
disp(tolTable);
writetable(tolTable,'SelectedDesign_OneAtATimeTolerance.csv');

%% Independent direct nodal-equation validation at 1 kHz, Vs normalized to 1 V
% Node Va is after R1 and before R2; Vo is the output node.
if design == 2
    s = 1i*2*pi*f1;
    Rpath = Rs + chosen(1);   % no branch between Rs and R1
    M = [1/Rpath + s*chosen(2) + 1/chosen(3), -1/chosen(3); ...
         -1/chosen(3), 1/chosen(3) + 1/RLnom + s*chosen(4)];
    rhs = [1/Rpath; 0];
    nodeVoltages = M\rhs;
    H_nodal = nodeVoltages(2);
    H_abcd = transferGain(chosen(1:4),design,Rs,RLnom,f1);
    fprintf('\nNodal validation at 1 kHz: |H_nodal|=%.9f, |H_ABCD|=%.9f, difference=%.3g\n', ...
        abs(H_nodal),abs(H_abcd),abs(H_nodal-H_abcd));
end

%% Design revision comparison: selected one-stage reference vs selected ladder
vA = [100 470e-9 NaN NaN];
vB = [100 150e-9 100 150e-9];
revData = [1 fmtGain(vA,1,Rs,RLnom,f1) fmtGain(vA,1,Rs,RLnom,f10); ...
           2 fmtGain(vB,2,Rs,RLnom,f1) fmtGain(vB,2,Rs,RLnom,f10)];
revisionTable = array2table(revData,'VariableNames',{'Design','Gain_1kHz','Gain_10kHz'});
disp(revisionTable);
writetable(revisionTable,'DesignRevision_Comparison.csv');

%% Local functions
function H = transferGain(v,design,Rs,RL,f)
    H = zeros(size(f));
    for n = 1:numel(f)
        s = 1i*2*pi*f(n);
        T = [1 v(1);0 1] * [1 0;s*v(2) 1];
        if design == 2
            T = T * [1 v(3);0 1] * [1 0;s*v(4) 1];
        end
        A=T(1,1); B=T(1,2); C=T(2,1); D=T(2,2);
        H(n) = 1/(A+B/RL+Rs*(C+D/RL));
    end
end
function [g1,g10] = gainsAt(v,design,Rs,RL,f1,f10)
    h = transferGain(v,design,Rs,RL,[f1 f10]);
    g1 = abs(h(1)); g10 = abs(h(2));
end
function [ok,minG1,maxG10] = robustCheck(v,design,Rs,loads,G1min,G10max,f1,f10)
    ncomp = 2; if design == 2, ncomp = 4; end
    corners = dec2bin(0:(2^ncomp-1)) - '0';
    cases = {v};
    for r = 1:size(corners,1)
        vv = v;
        for p = 1:ncomp
            if corners(r,p)==0, mult=0.95; else, mult=1.05; end
            vv(p) = vv(p)*mult;
        end
        cases{end+1} = vv; %#ok<AGROW>
    end
    minG1 = Inf; maxG10 = -Inf;
    for c = 1:numel(cases)
        for RL = loads
            [g1,g10] = gainsAt(cases{c},design,Rs,RL,f1,f10);
            minG1 = min(minG1,g1); maxG10 = max(maxG10,g10);
        end
    end
    ok = (minG1 >= G1min) && (maxG10 <= G10max);
end
function g = fmtGain(v,design,Rs,RL,f)
    g = abs(transferGain(v,design,Rs,RL,f));
end
