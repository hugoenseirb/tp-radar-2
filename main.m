clear; close all; clc;

%% Paramètres

Nobs = 10;          % nombre d'observations par réalisation
Nrealisation = 1000;
m = 4;              % moyenne ajoutée sous H1
var = 2;            % variance du bruit
sigma = sqrt(var);  % écart-type du bruit

%% Génération des réalisations


R_H0 = sigma * randn(Nrealisation, Nobs);        % H0 
R_H1 = m + sigma * randn(Nrealisation, Nobs);    % H1 

%% Somme des observations de chaque réalisation (statistique de décision)
S_H0 = sum(R_H0, 2);   
S_H1 = sum(R_H1, 2);

%% Affichage
figure;
histogram(S_H0, 'Normalization', 'pdf'); hold on;
histogram(S_H1, 'Normalization', 'pdf');
s = linspace(-20, 60, 500);
plot(s, 1/sqrt(2*pi*Nobs*var) * exp(-s.^2/(2*Nobs*var)), 'b', 'LineWidth', 2);
plot(s, 1/sqrt(2*pi*Nobs*var) * exp(-(s-Nobs*m).^2/(2*Nobs*var)), 'r', 'LineWidth', 2);
xlabel('\Sigma R_i'); ylabel('densité');
title('Somme des observations sous H_0 et H_1');
legend('H_0 (simulé)', 'H_1 (simulé)', 'H_0 (théorie)', 'H_1 (théorie)');x