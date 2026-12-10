clear; close all; clc;

%% 1) Déclaration des variables
Nobs = 10;            % Nombre d'observations
Nrealisation = 1000;  % Nombre de réalisations
m = 4;                % Moyenne ajoutée au bruit si l'hypothèse H1 est vraie
var = 2;              % Variance du bruit
Pfa_fix = 0.01;       % Probabilité de fausse alarme

%% 2) Bruit blanc gaussien : Nrealisation x Nobs, moyenne 0, variance var
bruit = sqrt(var) * randn(Nrealisation, Nobs);

%% 3) Vecteur hasard : 1 si H1 vraie, 0 si H0 vraie
hasard = randi([0 1], Nrealisation, 1);

%% 4) 
obs = bruit;
for i = 1:Nrealisation
    if hasard(i) == 1
        obs(i, :) = bruit(i, :) + m;
    end
end

%% 5) Seuil lambda selon Neyman-Pearson
sigma = sqrt(var);
lambda = sigma * sqrt(2*Nobs) * erfcinv(2*Pfa_fix);
disp(['Seuil lambda (Neyman-Pearson) = ' num2str(lambda)])

%% 6) Vecteur de décision : 1 si on décide H1, 0 si on décide H0
somme = sum(obs, 2);              % somme des Nobs observations de chaque réalisation
decision = double(somme > lambda); % 1 si la somme dépasse le seuil

%% 7) Pfa et Pd expérimentales
Pd_exp  = sum(decision == 1 & hasard == 1) / sum(hasard == 1);  % H1 décidé alors que H1 vraie
Pfa_exp = sum(decision == 1 & hasard == 0) / sum(hasard == 0);  % H1 décidé alors que H0 vraie

disp(['Pd expérimentale  = ' num2str(Pd_exp)])
disp(['Pfa expérimentale = ' num2str(Pfa_exp)])

%% 8) Pfa et Pd théoriques
Pfa_th = 0.5 * erfc(lambda / (sigma * sqrt(2*Nobs)));
Pd_th  = 0.5 * erfc((lambda - Nobs*m) / (sigma * sqrt(2*Nobs)));

disp(['Pfa théorique = ' num2str(Pfa_th) '   |  expérimentale = ' num2str(Pfa_exp)])
disp(['Pd  théorique = ' num2str(Pd_th)  '   |  expérimentale = ' num2str(Pd_exp)])

%% 9) Seuil en fonction de Pfa
Pfa_liste = logspace(-3, log10(0.5), 30);    % de 0.001 à 0.5
lambda_th_9   = zeros(size(Pfa_liste));
lambda_prat_9 = zeros(size(Pfa_liste));

somme_H0 = sum(sigma * randn(Nrealisation, Nobs), 2);   % sommes sous H0 seul
somme_H0_triee = sort(somme_H0, 'descend');

for i = 1:length(Pfa_liste)
    Pfa = Pfa_liste(i);
    lambda_th_9(i) = sigma * sqrt(2*Nobs) * erfcinv(2*Pfa);
    % pratique : seuil laissant passer une fraction Pfa des sommes H0
    lambda_prat_9(i) = somme_H0_triee(ceil(Pfa * Nrealisation));
end

figure;
semilogx(Pfa_liste, lambda_prat_9, 'o'); hold on;
semilogx(Pfa_liste, lambda_th_9, '-', 'LineWidth', 1.5);
grid on; xlabel('Pfa'); ylabel('Seuil \lambda');
title('Seuil en fonction de Pfa'); legend('Pratique', 'Théorie');

%% 10) Seuil en fonction de la variance du bruit
var_liste = 0.5:0.5:10;
lambda_th_10   = zeros(size(var_liste));
lambda_prat_10 = zeros(size(var_liste));

for i = 1:length(var_liste)
    s = sqrt(var_liste(i));
    lambda_th_10(i) = s * sqrt(2*Nobs) * erfcinv(2*Pfa_fix);
    somme_H0 = sort(sum(s * randn(Nrealisation, Nobs), 2), 'descend');
    lambda_prat_10(i) = somme_H0(ceil(Pfa_fix * Nrealisation));
end

figure;
plot(var_liste, lambda_prat_10, 'o'); hold on;
plot(var_liste, lambda_th_10, '-', 'LineWidth', 1.5);
grid on; xlabel('Variance du bruit'); ylabel('Seuil \lambda');
title(['Seuil en fonction de var (Pfa = ' num2str(Pfa_fix) ')']); legend('Pratique', 'Théorie');

%% 11) Pd en fonction de m
m_liste = 0:0.1:3;
Pd_th_11   = zeros(size(m_liste));
Pd_prat_11 = zeros(size(m_liste));
lambda_11 = sigma * sqrt(2*Nobs) * erfcinv(2*Pfa_fix);   % seuil NP (var = 2)

for i = 1:length(m_liste)
    mi = m_liste(i);
    Pd_th_11(i) = 0.5 * erfc((lambda_11 - Nobs*mi) / (sigma * sqrt(2*Nobs)));
    somme_H1 = sum(sigma * randn(Nrealisation, Nobs) + mi, 2);   % sommes sous H1
    Pd_prat_11(i) = mean(somme_H1 > lambda_11);
end

figure;
plot(m_liste, Pd_prat_11, 'o'); hold on;
plot(m_liste, Pd_th_11, '-', 'LineWidth', 1.5);
grid on; xlabel('m'); ylabel('Pd');
title(['Pd en fonction de m (Pfa = ' num2str(Pfa_fix) ')']); legend('Pratique', 'Théorie');