function write_csv(fileName, header, M)
% WRITE_CSV  Write a numeric matrix to a CSV file with a header line.
% Works the same in MATLAB and Octave.
%   fileName : output file
%   header   : cell array of column names
%   M        : numeric matrix (columns must match header)
fid = fopen(fileName, 'w');
fprintf(fid, '%s', header{1});
for j = 2:numel(header)
    fprintf(fid, ',%s', header{j});
end
fprintf(fid, '\n');
for i = 1:size(M, 1)
    fprintf(fid, '%.10g', M(i, 1));
    fprintf(fid, ',%.10g', M(i, 2:end));
    fprintf(fid, '\n');
end
fclose(fid);
end
