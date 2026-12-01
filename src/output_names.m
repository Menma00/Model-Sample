function names = output_names()
% OUTPUT_NAMES  Names of the 19 FEA responses stored by collect_data.
names = cell(1, 19);
for i = 1:10
    names{i} = sprintf('sigma%d', i);
end
for j = 1:8
    names{10 + j} = sprintf('u%d', j);
end
names{19} = 'W';
end
