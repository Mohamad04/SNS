clear; close all; clc;
addpath(fullfile(pwd,'src'));
rehash;

folderSrc = 'C:\Users\mhmd hajj\Desktop\FISE2027\Sem 4\SNS\SECU8917';
files = dir(fullfile(folderSrc, 'trace_AES_*_key=*_pti=*_cto=*.csv'));
N = numel(files);
fprintf('Nb CSV = %d\n', N);

% --- Sanity check (1 fichier) ---
meta1 = parse_name(files(1).name);
t1 = read_trace_csv(fullfile(folderSrc, files(1).name));
fprintf("idx=%d | T=%d\n", meta1.idx, numel(t1));

%% ==============================
%  (Optionnel) Figures : traces + moyenne + std
%  Fais-le 1 seule fois, ensuite tu peux commenter cette section
%% ==============================
figure;hold on;
ti = read_trace_csv(fullfile(folderSrc, files(1).name));
plot(t1);title('Traces 1er Round'); grid on;

figure; hold on;
for i = 1:5
    ti = read_trace_csv(fullfile(folderSrc, files(i).name));
    plot(ti);
end
title('Traces brutes'); grid on;

K = 300;
T = 4000;
M = zeros(1,T,'single');
S2 = zeros(1,T,'single');

for i = 1:K
    ti = read_trace_csv(fullfile(folderSrc, files(i).name));
    M  = M + ti;
    S2 = S2 + ti.^2;
end
M = M / K;
V = S2 / K - M.^2;
STD = sqrt(max(V,0));

figure; plot(M);   title('Moyenne (K traces)'); grid on;
figure; plot(STD); title('Ecart-type (K traces)'); grid on;

%% ==============================
%  Fenêtre + Cache (LOAD ou BUILD)
%% ==============================
i0 = 2800;
i1 = 3250;
Tw = i1 - i0 + 1;

Nuse = 2000;  % debug
if ~exist('results','dir'), mkdir('results'); end

cacheFile = sprintf('results/cache_w%d_%d_N%d.mat', i0, i1, Nuse);

if exist(cacheFile,'file')
    % >>> ICI le LOAD du cache <<<
    load(cacheFile, 'CTO', 'Lwin', 'i0', 'i1');
    disp(['Cache chargé : ' cacheFile]);

else
    % >>> ICI construction du cache si absent <<<
    CTO  = zeros(Nuse, 16, 'uint8');
    Lwin = zeros(Nuse, Tw, 'single');

    for i = 1:Nuse
        meta = parse_name(files(i).name);
        CTO(i,:) = meta.cto;

        t = read_trace_csv(fullfile(folderSrc, files(i).name));
        Lwin(i,:) = t(i0:i1);
    end

    save(cacheFile, 'CTO', 'Lwin', 'i0', 'i1', '-v7.3');
    disp(['Cache construit et sauvegardé : ' cacheFile]);
end

%% ==============================
%  CPA
%% ==============================
C = aes_consts();   % invSBox + HW

b = 1;
out = cpa_byte_fast(Lwin, CTO(:,b), C.invSBox, C.HW);
fprintf('Byte %d => best k = 0x%02X, score=%.4f, time=%d\n', ...
    b, out.bestKey, out.bestScore, out.bestTime);

for Ntest = [500 1000 2000]
    out = cpa_byte_fast(Lwin(1:Ntest,:), CTO(1:Ntest,1), C.invSBox, C.HW);
    fprintf('N=%d => k=0x%02X score=%.4f\n', Ntest, out.bestKey, out.bestScore);
end
