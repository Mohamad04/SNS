function out = cpa_byte_xor(L, ctoByte, HW)
    ctoByte = uint8(ctoByte(:));
    Ld = double(L);

    % centrer traces
    Lc = Ld - mean(Ld,1);
    denomL = sqrt(sum(Lc.^2,1));
    denomL(denomL==0) = eps;

    keys = uint8(0:255);
    X = bsxfun(@bitxor, ctoByte, keys);          % N x 256
    Phi = double(HW(double(X)+1));               % N x 256

    Phi = Phi - mean(Phi,1);
    denomP = sqrt(sum(Phi.^2,1));
    denomP(denomP==0) = eps;

    R = (Phi.' * Lc) ./ (denomP.' * denomL);

    [scorePerKey, tIdx] = max(abs(R), [], 2);
    [bestScore, bestIdx] = max(scorePerKey);

    out.bestKey   = uint8(bestIdx - 1);
    out.bestScore = bestScore;
    out.bestTime  = tIdx(bestIdx);
    out.scores    = scorePerKey;
end
