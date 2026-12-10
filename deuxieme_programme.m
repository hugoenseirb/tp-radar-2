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


