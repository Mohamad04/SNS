function out = cpa_byte_fast(L, ctoByte, invSBox, HW)
    % CPA ordre 1 sur le point Z''' : HW( invSBox( ctoByte XOR k ) )
    %
    % L       : N x T   (single ou double) -> traces fenêtrées
    % ctoByte : N x 1   (uint8)            -> un octet du ciphertext pour chaque trace
    % invSBox : 1 x 256 (uint8)
    % HW      : 1 x 256 (uint8)

    % forcer les formes/types
    ctoByte = uint8(ctoByte(:));
    Ld = double(L);

    % 1) Centrage des traces
    Lc = Ld - mean(Ld, 1);               % N x T
    denomL = sqrt(sum(Lc.^2, 1));        % 1 x T
    denomL(denomL == 0) = eps;

    % 2) Construire Phi pour 256 hypothèses (N x 256)
    keys = uint8(0:255);                 % 1 x 256

    % Compatible toutes versions Matlab : bsxfun
    X = bsxfun(@bitxor, ctoByte, keys);  % N x 256

    V = invSBox(double(X) + 1);          % N x 256 (uint8)
    Phi = double(HW(double(V) + 1));     % N x 256 (double)

    % 3) Centrage Phi
    Phi = Phi - mean(Phi, 1);            % N x 256
    denomP = sqrt(sum(Phi.^2, 1));       % 1 x 256
    denomP(denomP == 0) = eps;

    % 4) Corrélation : R = corr(Phi(:,k), L(:,t))
    %    (256 x T)
    R = (Phi.' * Lc) ./ (denomP.' * denomL);

    % 5) Score par clé = max_t |R(k,t)|
    [scorePerKey, tIdx] = max(abs(R), [], 2);
    [bestScore, bestIdx] = max(scorePerKey);

    out.bestKey   = uint8(bestIdx - 1);
    out.bestScore = bestScore;
    out.bestTime  = tIdx(bestIdx);
    out.scores    = scorePerKey;
end
