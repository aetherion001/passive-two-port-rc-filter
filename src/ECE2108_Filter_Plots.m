%% ECE2108 - Plot comparison and load-variation figures
% Run ECE2108_Final_Robust_Filter.m first.
% This script reads SelectedDesign_Settings_Final.csv, creates two figure
% windows, and saves both figures as PNG files in the current folder.

clear; clc; close all;
settingsFile = 'SelectedDesign_Settings_Final.csv';
if exist(settingsFile, 'file') ~= 2
    error(['Cannot find ' settingsFile '. Run ECE2108_Final_Robust_Filter.m first.']);
end
S = readtable(settingsFile);

design = S.DesignCode(1);
Rs = S.Rs_Ohm(1);
RLnom = S.RLnom_Ohm(1);
G1min = S.G1min(1);
G10max = S.G10max(1);
f1 = S.f1_Hz(1);
f10 = S.f10_Hz(1);
chosen = [S.R1_Ohm(1), S.C1_F(1), S.R2_Ohm(1), S.C2_F(1)];
fPlot = logspace(2,5,801);   % 100 Hz to 100 kHz
loads = [RLnom 5000 20000];
loadNames = {'Nominal 10 kOhm','Lower 5 kOhm','Higher 20 kOhm'};

% Reference designs used to show the revision from a single stage to a ladder.
vA = [100 470e-9 NaN NaN];
vB = [100 150e-9 100 150e-9];

%% Figure 1: Design A and Design B comparison at nominal load
fig1 = figure('Name','Nominal-load design comparison','Color','w');
subplot(2,1,1); hold on; grid on;
hA = transferGain(vA,1,Rs,RLnom,fPlot);
hB = transferGain(vB,2,Rs,RLnom,fPlot);
semilogx(fPlot,abs(hA),'LineWidth',1.6,'DisplayName','Design A');
semilogx(fPlot,abs(hB),'LineWidth',1.6,'DisplayName','Design B');
xline(f1,'--','1 kHz','HandleVisibility','off');
xline(f10,':','10 kHz','HandleVisibility','off');
yline(G1min,'--','Gain target 0.80','HandleVisibility','off');
yline(G10max,':','Gain ceiling 0.25','HandleVisibility','off');
xlabel('Frequency (Hz)'); ylabel('|V_o/V_s|');
title('Magnitude response at R_L = 10 kOhm');
legend('Location','best');

subplot(2,1,2); hold on; grid on;
semilogx(fPlot,angle(hA)*180/pi,'LineWidth',1.6,'DisplayName','Design A');
semilogx(fPlot,angle(hB)*180/pi,'LineWidth',1.6,'DisplayName','Design B');
xline(f1,'--','1 kHz','HandleVisibility','off');
xline(f10,':','10 kHz','HandleVisibility','off');
xlabel('Frequency (Hz)'); ylabel('Phase (degrees)');
title('Phase response at R_L = 10 kOhm');
legend('Location','best');
saveas(fig1,'ECE2108_Figure1_Design_Comparison.png');

%% Figure 2: Selected design under the three load values
fig2 = figure('Name','Selected design - load variation','Color','w');
subplot(2,1,1); hold on; grid on;
for k = 1:numel(loads)
    hh = transferGain(chosen,design,Rs,loads(k),fPlot);
    semilogx(fPlot,abs(hh),'LineWidth',1.6,'DisplayName',loadNames{k});
end
xline(f1,'--','1 kHz','HandleVisibility','off');
xline(f10,':','10 kHz','HandleVisibility','off');
yline(G1min,'--','Gain target 0.80','HandleVisibility','off');
yline(G10max,':','Gain ceiling 0.25','HandleVisibility','off');
xlabel('Frequency (Hz)'); ylabel('|V_o/V_s|');
title('Selected-design magnitude response across load values');
legend('Location','best');

subplot(2,1,2); hold on; grid on;
for k = 1:numel(loads)
    hh = transferGain(chosen,design,Rs,loads(k),fPlot);
    semilogx(fPlot,angle(hh)*180/pi,'LineWidth',1.6,'DisplayName',loadNames{k});
end
xline(f1,'--','1 kHz','HandleVisibility','off');
xline(f10,':','10 kHz','HandleVisibility','off');
xlabel('Frequency (Hz)'); ylabel('Phase (degrees)');
title('Selected-design phase response across load values');
legend('Location','best');
saveas(fig2,'ECE2108_Figure2_Load_Variation.png');

fprintf('Created two figures and saved their PNG files in: %s\n',pwd);
fprintf('Selected design code: %d (1 = single RC section, 2 = two-section ladder)\n',design);

%% Local function: transfer function from the ABCD matrix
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
