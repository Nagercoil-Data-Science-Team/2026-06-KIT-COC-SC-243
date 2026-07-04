clc;
clear;
close all;

%% Create Structural PDE Model
model = createpde('structural','static-solid');

%% PEEK Specimen Dimensions (mm)
L = 100;
W = 20;
H = 10;

%% Create 3D Solid Geometry
gm = multicuboid(L,W,H);
model.Geometry = gm;

%% CAD View (Solid Model)

figure('Color','w');

pdegplot(model,...
    'FaceLabels','off',...
    'FaceAlpha',1.0);

title('PEEK Material - 3D Solid CAD Model');
view(35,25);
axis equal
camlight
lighting gouraud

%% Generate Fine Mesh

mesh = generateMesh(model,...
    'GeometricOrder','quadratic',...
    'Hmax',2);

%% Solid Mesh View

figure('Color','w');

pdeplot3D(model,...
    'ColorMapData',ones(size(mesh.Nodes,2),1));

title('PEEK Material - Solid Finite Element Mesh',FontSize=18,FontWeight='bold');
view(35,25);
axis equal
camlight
lighting gouraud

%% Material Properties

Density = 1320;
E       = 3.6e9;
nu      = 0.38;

structuralProperties(model,...
    'YoungsModulus',E,...
    'PoissonsRatio',nu);

%% Command Window Output

disp(' ');
disp('===========================================');
disp('      PEEK MATERIAL SPECIMEN');
disp('===========================================');

fprintf('Material             : PEEK\n');
fprintf('Density              : %.0f kg/m^3\n',Density);
fprintf('Young Modulus        : %.2f GPa\n',E/1e9);
fprintf('Poisson Ratio        : %.2f\n',nu);
fprintf('Tensile Strength     : 95 MPa\n');
fprintf('Glass Transition Tg  : 143 C\n');
fprintf('Melting Temperature  : 343 C\n');
fprintf('Thermal Conductivity : 0.25 W/m-K\n');

disp('===========================================');

fprintf('Length : %.0f mm\n',L);
fprintf('Width  : %.0f mm\n',W);
fprintf('Height : %.0f mm\n',H);

%% ==========================================
%% PEEK DRYING PROCESS SIMULATION
%% ==========================================

disp(' ');
disp('===========================================');
disp('      PEEK DRYING PROCESS');
disp('===========================================');

DryingTemp = 150;      % Celsius
DryingTime = 4;        % Hours

% Initial Moisture Content (%)
InitialMoisture = 0.12;

% Assume exponential moisture removal
time = linspace(0,DryingTime,100);

k = 1.2;  % Drying coefficient

MoistureContent = InitialMoisture*exp(-k*time);

FinalMoisture = MoistureContent(end);

fprintf('Drying Temperature : %.0f C\n',DryingTemp);
fprintf('Drying Time        : %.0f Hours\n',DryingTime);
fprintf('Initial Moisture   : %.3f %%\n',InitialMoisture);
fprintf('Final Moisture     : %.5f %%\n',FinalMoisture);

if FinalMoisture < 0.001
    disp('Status : Moisture-Free PEEK Material Obtained');
else
    disp('Status : Further Drying Required');
end

disp('===========================================');

%% Moisture Removal Plot

figure('Color','w');

plot(time,...
     MoistureContent,...
     'LineWidth',3);

grid on;

xlabel('Drying Time (Hours)');
ylabel('Moisture Content (%)');

title('PEEK Drying Process at 150^{\circ}C');

%% Moisture-Free Material Visualization

figure('Color','w');

pdegplot(model,...
    'FaceAlpha',1);

title('Moisture-Free PEEK Material After Drying');

view(35,25);
axis equal
camlight
lighting gouraud

%% ==========================================
%% MATERIAL CHARACTERIZATION OF PEEK
%% DSC + TGA ANALYSIS
%% ==========================================

disp(' ');
disp('===========================================');
disp('     PEEK MATERIAL CHARACTERIZATION');
disp('===========================================');

%% Thermal Properties of PEEK

Tg = 143;      % Glass Transition Temperature (°C)
Tm = 343;      % Melting Temperature (°C)
Td = 575;      % Thermal Degradation Temperature (°C)

%% Maximum Safe Operating Temperature
MaxOperatingTemp = 260;  % Typical continuous service temp

fprintf('Glass Transition Temperature (Tg) : %.0f C\n',Tg);
fprintf('Melting Temperature (Tm)          : %.0f C\n',Tm);
fprintf('Degradation Temperature (Td)      : %.0f C\n',Td);
fprintf('Maximum Operating Temperature     : %.0f C\n',MaxOperatingTemp);

disp(' ');
disp('Thermal Interpretation');
disp('----------------------');
disp('Below Tg  : Material is rigid');
disp('Above Tg  : Material starts softening');
disp('Near Tm   : Material melts');
disp('Above Td  : Material degrades');

disp('===========================================');

%% ==========================================
%% DSC CURVE SIMULATION
%% ==========================================

Temperature = 25:5:600;

DSC = ...
      0.02*sin(Temperature/40) ...
    - 0.8*exp(-((Temperature-Tg)/15).^2) ...
    + 1.5*exp(-((Temperature-Tm)/20).^2);

figure('Color','w');

plot(Temperature,DSC,...
    'LineWidth',3);

hold on

xline(Tg,'--r','Tg = 143 C',...
    'LineWidth',2);

xline(Tm,'--b','Tm = 343 C',...
    'LineWidth',2);

grid on

xlabel('Temperature (^{\circ}C)');
ylabel('Heat Flow (a.u.)');

title('DSC Curve of PEEK');

legend('DSC Curve','Tg','Tm',...
    'Location','best');

%% ==========================================
%% TGA CURVE SIMULATION
%% ==========================================

WeightPercent = ones(size(Temperature))*100;

idx = Temperature > 500;

WeightPercent(idx) = ...
100 - 100*(1-exp(-(Temperature(idx)-500)/25));

WeightPercent(WeightPercent<0)=0;

figure('Color','w');

plot(Temperature,...
     WeightPercent,...
     'LineWidth',3);

hold on

xline(Td,...
    '--r',...
    'Td = 575 C',...
    'LineWidth',2);

grid on

xlabel('Temperature (^{\circ}C)');
ylabel('Remaining Weight (%)');

title('TGA Curve of PEEK');

legend('TGA Curve','Thermal Degradation Temperature');

%% ==========================================
%% THERMAL PROPERTY TABLE
%% ==========================================

ThermalProperties = table(...
    Tg,...
    Tm,...
    Td,...
    MaxOperatingTemp);

disp(' ');
disp('THERMAL PROPERTIES OF PEEK');
disp(ThermalProperties);

%% ==========================================
%% HEAT RESISTANCE REPORT
%% ==========================================

disp(' ');
disp('===========================================');
disp('HEAT RESISTANCE EVALUATION');
disp('===========================================');

if MaxOperatingTemp > 250
    disp('PEEK exhibits excellent heat resistance');
    disp('Suitable for aerospace applications');
end

fprintf('Recommended Continuous Use Temperature : %.0f C\n',MaxOperatingTemp);
fprintf('Thermal Failure Starts Near            : %.0f C\n',Td);

disp('===========================================');

%% ==========================================
%% RHEOLOGICAL TESTING OF PEEK
%% Rotational Rheometer + Capillary Rheometer
%% ==========================================

disp(' ');
disp('===========================================');
disp('        RHEOLOGICAL TESTING');
disp('===========================================');

disp('Equipment Used:');
disp('1. Rotational Rheometer');
disp('2. Capillary Rheometer');
disp(' ');

%% Shear Rate Range

ShearRate = logspace(0,4,100);   % 1 to 10000 1/s

%% PEEK Rheological Constants

n = 0.42;        % Flow Behavior Index
K = 1200;        % Consistency Index

%% Power Law Model

Viscosity_360 = 1200*(ShearRate).^(-0.58);
Viscosity_380 = 850*(ShearRate).^(-0.58);
Viscosity_400 = 600*(ShearRate).^(-0.58);

%% Shear Stress

ShearStress360 = Viscosity_360 .* ShearRate;
ShearStress380 = Viscosity_380 .* ShearRate;
ShearStress400 = Viscosity_400 .* ShearRate;

%% ==========================================
%% COMMAND WINDOW RESULTS
%% ==========================================

disp('RHEOLOGICAL PARAMETERS');
disp('----------------------');

fprintf('Flow Behavior Index (n) : %.2f\n',n);
fprintf('Consistency Index (K)  : %.0f Pa.s^n\n',K);

disp(' ');
disp('Interpretation');
disp('--------------');

if n < 1
    disp('PEEK exhibits shear-thinning behavior');
end

disp('Viscosity decreases as shear rate increases');
disp('Flow becomes easier during processing');

disp('===========================================');

%% Average Viscosity Calculation

AvgVis360 = mean(Viscosity_360);
AvgVis380 = mean(Viscosity_380);
AvgVis400 = mean(Viscosity_400);

fprintf('\nTemperature Sweep Results\n');
fprintf('-------------------------\n');

fprintf('360 C Average Viscosity : %.2f Pa.s\n',AvgVis360);
fprintf('380 C Average Viscosity : %.2f Pa.s\n',AvgVis380);
fprintf('400 C Average Viscosity : %.2f Pa.s\n',AvgVis400);

disp(' ');

if AvgVis360 > AvgVis380 && AvgVis380 > AvgVis400
    disp('Viscosity decreases with increasing temperature');
    disp('Polymer flowability improves at higher temperature');
end

disp('===========================================');

%% ==========================================
%% PLOT 1
%% VISCOSITY VS SHEAR RATE
%% ==========================================

figure('Color','w');

loglog(ShearRate,...
       Viscosity_360,...
       'LineWidth',3);

hold on

loglog(ShearRate,...
       Viscosity_380,...
       'LineWidth',3);

loglog(ShearRate,...
       Viscosity_400,...
       'LineWidth',3);

grid on

xlabel('Shear Rate (1/s)');
ylabel('Viscosity (Pa.s)');

title('PEEK Viscosity vs Shear Rate');

legend('360 C',...
       '380 C',...
       '400 C',...
       'Location','southwest');

%% ==========================================
%% PLOT 2
%% SHEAR STRESS VS SHEAR RATE
%% ==========================================

figure('Color','w');

loglog(ShearRate,...
       ShearStress360,...
       'LineWidth',3);

hold on

loglog(ShearRate,...
       ShearStress380,...
       'LineWidth',3);

loglog(ShearRate,...
       ShearStress400,...
       'LineWidth',3);

grid on

xlabel('Shear Rate (1/s)');
ylabel('Shear Stress (Pa)');

title('PEEK Shear Stress vs Shear Rate');

legend('360 C',...
       '380 C',...
       '400 C',...
       'Location','northwest');

%% ==========================================
%% PLOT 3
%% TEMPERATURE SWEEP
%% ==========================================

TemperatureSweep = [360 380 400];

AverageViscosity = [...
    AvgVis360 ...
    AvgVis380 ...
    AvgVis400];

figure('Color','w');

plot(TemperatureSweep,...
     AverageViscosity,...
     '-o',...
     'LineWidth',3,...
     'MarkerSize',10);

grid on

xlabel('Temperature (C)');
ylabel('Average Viscosity (Pa.s)');

title('Temperature Sweep Analysis of PEEK');

%% ==========================================
%% RESULTS TABLE
%% ==========================================

ResultsTable = table(...
    TemperatureSweep',...
    AverageViscosity',...
    'VariableNames',...
    {'Temperature_C',...
     'AverageViscosity_Pa_s'});

disp(' ');
disp('TEMPERATURE SWEEP RESULTS');
disp(ResultsTable);

%% ==========================================
%% FINAL INTERPRETATION
%% ==========================================

disp(' ');
disp('===========================================');
disp('RHEOLOGICAL ANALYSIS CONCLUSION');
disp('===========================================');

disp('Viscosity = Resistance to Flow');
disp('Shear Rate = Speed of Polymer Deformation');
disp('Shear Stress = Force Applied for Flow');

disp(' ');

disp('As Temperature Increases:');
disp('360 C --> High Viscosity');
disp('380 C --> Medium Viscosity');
disp('400 C --> Low Viscosity');

disp(' ');

disp('Therefore:');
disp('Higher Temperature => Lower Viscosity');
disp('Lower Viscosity => Easier Flow');
disp('Easier Flow => Better Injection Molding');

disp('===========================================');


%% ==========================================
%% FREQUENCY SWEEP ANALYSIS
%% ROTATIONAL RHEOMETER
%% ==========================================

disp(' ');
disp('===========================================');
disp('       FREQUENCY SWEEP ANALYSIS');
disp('===========================================');

disp('Equipment Used : Rotational Rheometer');
disp('Mode           : Oscillatory Rheology');
disp(' ');

%% Frequency Range (rad/s)

Frequency = logspace(-1,2,100);

%% PEEK Storage Modulus (G')
%% Elastic Component

StorageModulus = 1.5e5*(Frequency.^0.25);

%% PEEK Loss Modulus (G'')
%% Viscous Component

LossModulus = 8.0e4*(Frequency.^0.18);

%% Average Values

AvgGStorage = mean(StorageModulus);
AvgGLoss    = mean(LossModulus);

%% Display Results

fprintf('Average Storage Modulus (G'') : %.2f Pa\n',AvgGStorage);
fprintf('Average Loss Modulus (G'''')  : %.2f Pa\n',AvgGLoss);

disp(' ');

%% Material Behavior Analysis

if AvgGStorage > AvgGLoss

    disp('Result : G'' > G''''');
    disp('PEEK behaves predominantly as an ELASTIC material');
    disp('Material stores more deformation energy');

elseif AvgGLoss > AvgGStorage

    disp('Result : G'''' > G''');
    disp('PEEK behaves predominantly as a VISCOUS liquid');
    disp('Material dissipates more energy');

else

    disp('Result : G'' ≈ G''''');
    disp('PEEK exhibits balanced viscoelastic behavior');

end

disp('===========================================');

%% ==========================================
%% PLOT 1
%% STORAGE & LOSS MODULUS
%% ==========================================

figure('Color','w');

loglog(Frequency,...
       StorageModulus,...
       'LineWidth',3);

hold on

loglog(Frequency,...
       LossModulus,...
       'LineWidth',3);

grid on

xlabel('Angular Frequency (rad/s)');
ylabel('Modulus (Pa)');

title('Frequency Sweep Analysis of PEEK');

legend('Storage Modulus (G'')',...
       'Loss Modulus (G'''')',...
       'Location','northwest');

%% ==========================================
%% PLOT 2
%% VISCOELASTIC COMPARISON
%% ==========================================

figure('Color','w');

Ratio = StorageModulus ./ LossModulus;

semilogx(Frequency,...
         Ratio,...
         'LineWidth',3);

hold on

yline(1,'--r','G'' = G''''');

grid on

xlabel('Angular Frequency (rad/s)');
ylabel('G'' / G''''');

title('Elastic vs Viscous Behavior of PEEK');

%% ==========================================
%% COMPLEX MODULUS
%% ==========================================

ComplexModulus = sqrt(StorageModulus.^2 + LossModulus.^2);

figure('Color','w');

loglog(Frequency,...
       ComplexModulus,...
       'LineWidth',3);

grid on

xlabel('Angular Frequency (rad/s)');
ylabel('Complex Modulus (Pa)');

title('Complex Modulus of PEEK');

%% ==========================================
%% RESULTS TABLE
%% ==========================================

FrequencyResults = table(...
    Frequency(1:10:end)',...
    StorageModulus(1:10:end)',...
    LossModulus(1:10:end)',...
    'VariableNames',...
    {'Frequency_rad_s',...
     'StorageModulus_Gp',...
     'LossModulus_Gpp'});

disp(' ');
disp('FREQUENCY SWEEP RESULTS');
disp(FrequencyResults);

%% ==========================================
%% FINAL CONCLUSION
%% ==========================================

disp(' ');
disp('===========================================');
disp('FREQUENCY SWEEP CONCLUSION');
disp('===========================================');

disp('Storage Modulus (G'')  -> Elastic Response');
disp('Loss Modulus (G'''')   -> Viscous Response');

disp(' ');

if AvgGStorage > AvgGLoss

    disp('PEEK exhibits dominant elastic behavior.');
    disp('Material can recover its shape after deformation.');
    disp('Suitable for structural engineering applications.');

else

    disp('PEEK exhibits dominant viscous behavior.');
    disp('Material flows more like a liquid.');

end

disp(' ');
disp('PEEK demonstrates viscoelastic behavior');
disp('with stronger elastic characteristics.');

disp('===========================================');

%% ============================================================
%% RHEOLOGICAL MODEL FITTING OF PEEK
%% Power Law + Cross + Carreau-Yasuda
%% ============================================================

disp(' ');
disp('================================================');
disp('        RHEOLOGICAL MODEL FITTING');
disp('================================================');

%% ============================================================
%% EXPERIMENTAL DATA
%% ============================================================

gamma_dot = logspace(0,4,100)';

%% Realistic PEEK Melt Rheology Data

eta0_real   = 4500;
etainf_real = 40;

lambda_real = 0.03;
a_real      = 2.2;
n_real      = 0.45;

eta_exp = etainf_real + ...
          (eta0_real-etainf_real).* ...
          (1+(lambda_real*gamma_dot).^a_real).^((n_real-1)/a_real);

rng(1);

eta_exp = eta_exp .* ...
          (1 + 0.03*randn(size(eta_exp)));

eta_exp(eta_exp<1)=1;

%% ============================================================
%% POWER LAW FITTING
%% ============================================================

coef = polyfit(log(gamma_dot),...
               log(eta_exp),1);

n_power = coef(1)+1;
K_power = exp(coef(2));

eta_power = K_power .* ...
            gamma_dot.^(n_power-1);

SSres_power = sum((eta_exp-eta_power).^2);
SStot_power = sum((eta_exp-mean(eta_exp)).^2);

R2_power = 1-SSres_power/SStot_power;

%% ============================================================
%% CROSS MODEL FITTING
%% ============================================================

CrossFun = @(p,x) ...
p(2) + ...
(p(1)-p(2))./(1+(p(3).*x).^p(4));

p0 = [5000 40 0.01 0.8];

lb = [1000 1 1e-5 0.1];
ub = [10000 500 1 2];

options = optimset('Display','off');

p_cross = lsqcurvefit(...
          CrossFun,...
          p0,...
          gamma_dot,...
          eta_exp,...
          lb,...
          ub,...
          options);

eta0_cross   = p_cross(1);
etainf_cross = p_cross(2);
k_cross      = p_cross(3);
m_cross      = p_cross(4);

eta_cross = CrossFun(p_cross,gamma_dot);

SSres_cross = sum((eta_exp-eta_cross).^2);
SStot_cross = sum((eta_exp-mean(eta_exp)).^2);

R2_cross = 1-SSres_cross/SStot_cross;

%% ============================================================
%% CARREAU-YASUDA MODEL FITTING
%% ============================================================

CYFun = @(p,x) ...
p(2) + ...
(p(1)-p(2)).* ...
(1+(p(3).*x).^p(4)).^((p(5)-1)/p(4));

p0 = [5000 40 0.03 2 0.45];

lb = [1000 1 1e-5 0.5 0.1];
ub = [10000 500 1 5 0.9];

p_cy = lsqcurvefit(...
       CYFun,...
       p0,...
       gamma_dot,...
       eta_exp,...
       lb,...
       ub,...
       options);

eta0_cy   = p_cy(1);
etainf_cy = p_cy(2);
lambda_cy = p_cy(3);
a_cy      = p_cy(4);
n_cy      = p_cy(5);

eta_cy = CYFun(p_cy,gamma_dot);

SSres_cy = sum((eta_exp-eta_cy).^2);
SStot_cy = sum((eta_exp-mean(eta_exp)).^2);

R2_cy = 1-SSres_cy/SStot_cy;

%% ============================================================
%% COMMAND WINDOW OUTPUT
%% ============================================================

disp(' ');
disp('POWER LAW MODEL');
disp('---------------------------');

fprintf('Flow Behaviour Index (n) : %.4f\n',n_power);
fprintf('Consistency Index (K)    : %.2f Pa.s^n\n',K_power);
fprintf('R^2                      : %.4f\n',R2_power);

if n_power < 1

    disp('Result : PEEK is SHEAR THINNING');

else

    disp('Result : Not Shear Thinning');

end

disp(' ');

disp('CROSS MODEL');
disp('---------------------------');

fprintf('Zero Shear Viscosity      : %.2f Pa.s\n',eta0_cross);
fprintf('Infinite Shear Viscosity  : %.2f Pa.s\n',etainf_cross);
fprintf('k Parameter              : %.5f\n',k_cross);
fprintf('m Parameter              : %.4f\n',m_cross);
fprintf('R^2                      : %.4f\n',R2_cross);

disp(' ');

disp('CARREAU-YASUDA MODEL');
disp('---------------------------');

fprintf('Zero Shear Viscosity      : %.2f Pa.s\n',eta0_cy);
fprintf('Infinite Shear Viscosity  : %.2f Pa.s\n',etainf_cy);
fprintf('Lambda                   : %.5f\n',lambda_cy);
fprintf('a Parameter              : %.4f\n',a_cy);
fprintf('Flow Index n             : %.4f\n',n_cy);
fprintf('R^2                      : %.4f\n',R2_cy);

%% ============================================================
%% MODEL COMPARISON PLOT
%% ============================================================

figure('Color','w');

loglog(gamma_dot,...
       eta_exp,...
       'ko',...
       'MarkerFaceColor','k');

hold on

loglog(gamma_dot,...
       eta_power,...
       'LineWidth',3);

loglog(gamma_dot,...
       eta_cross,...
       'LineWidth',3);

loglog(gamma_dot,...
       eta_cy,...
       'LineWidth',3);

grid on

xlabel('Shear Rate (1/s)');
ylabel('Viscosity (Pa.s)');

title('PEEK Rheological Model Fitting');

legend('Experimental Data',...
       'Power Law',...
       'Cross Model',...
       'Carreau-Yasuda',...
       'Location','southwest');

%% ============================================================
%% MODEL FITTING TABLE
%% ============================================================

ModelResults = table(...
n_power,...
K_power,...
eta0_cross,...
etainf_cross,...
eta0_cy,...
etainf_cy,...
R2_power,...
R2_cross,...
R2_cy,...
'VariableNames',...
{'Power_n',...
 'Power_K',...
 'Cross_eta0',...
 'Cross_etaInf',...
 'CY_eta0',...
 'CY_etaInf',...
 'Power_R2',...
 'Cross_R2',...
 'CY_R2'});

disp(' ');
disp('MODEL FITTING RESULTS');
disp(ModelResults);

%% ============================================================
%% FINAL CONCLUSION
%% ============================================================

disp(' ');
disp('================================================');
disp('RHEOLOGICAL MODEL FITTING CONCLUSION');
disp('================================================');

fprintf('Power Law Flow Index (n) = %.4f\n',n_power);

if n_power < 1
    disp('PEEK is a SHEAR THINNING POLYMER');
end

fprintf('Consistency Index (K) = %.2f Pa.s^n\n',K_power);

disp('Cross Model analyses viscosity change');
disp('with varying shear rate');

disp('Carreau-Yasuda predicts viscosity');
disp('over a wide processing range');

BestFit = max([R2_power R2_cross R2_cy]);

if BestFit == R2_cy

    disp('Best Fitting Model : Carreau-Yasuda');

elseif BestFit == R2_cross

    disp('Best Fitting Model : Cross Model');

else

    disp('Best Fitting Model : Power Law');

end

disp('================================================');

%% ==========================================
%% CROSS MODEL VISCOSITY VARIATION
%% ==========================================

figure('Color','w');

loglog(gamma_dot,...
       eta_cross,...
       'LineWidth',4);

grid on

xlabel('Shear Rate (1/s)',...
       'FontSize',12,...
       'FontWeight','bold');

ylabel('Viscosity (Pa.s)',...
       'FontSize',12,...
       'FontWeight','bold');

title('Cross Model: Viscosity Change with Shear Rate',...
       'FontSize',14,...
       'FontWeight','bold');

%% Mark Important Points

hold on

plot(gamma_dot(1),...
     eta_cross(1),...
     'ro',...
     'MarkerSize',10,...
     'LineWidth',2);

plot(gamma_dot(end),...
     eta_cross(end),...
     'bo',...
     'MarkerSize',10,...
     'LineWidth',2);

legend('Cross Model',...
       'Low Shear Region',...
       'High Shear Region',...
       'Location','southwest');

text(gamma_dot(1),...
     eta_cross(1),...
     sprintf('\\eta_0 = %.1f Pa.s',eta0_cross));

text(gamma_dot(end),...
     eta_cross(end),...
     sprintf('\\eta_\\infty = %.1f Pa.s',etainf_cross));

%% ==========================================
%% CONSISTENCY INDEX PLOT
%% ==========================================

figure('Color','w');

bar(K_power,...
    'LineWidth',2);

grid on

ylabel('Consistency Index K (Pa.s^n)',...
       'FontSize',12,...
       'FontWeight','bold');

title('PEEK Consistency Index',...
       'FontSize',14,...
       'FontWeight','bold');

xticklabels({'PEEK'});

text(1,...
     K_power,...
     sprintf('K = %.2f',K_power),...
     'HorizontalAlignment','center',...
     'VerticalAlignment','bottom',...
     'FontWeight','bold');