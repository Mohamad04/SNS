function meta = parse_name(fname)
    pat = "trace_AES_(\d+)_key=([0-9a-f]{32})_pti=([0-9a-f]{32})_cto=([0-9a-f]{32})\.csv$";
    tok = regexp(fname, pat, 'tokens', 'once');

    meta.idx = str2double(tok{1});
    meta.key = uint8(sscanf(tok{2}, '%2x').'); % 1x16
    meta.pti = uint8(sscanf(tok{3}, '%2x').');
    meta.cto = uint8(sscanf(tok{4}, '%2x').');
end
