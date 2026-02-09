function t = read_trace_csv(fullpath)
    fid = fopen(fullpath, 'r');
    c = textscan(fid, '%f', 'Delimiter', ',');
    fclose(fid);
    t = single(c{1}).';   % 1 x T
end
