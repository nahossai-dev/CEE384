%% EXTRA THOUGHTS: Names that transitioned male↔female
% 
% This script is OPTIONAL. It goes deeper:
% Which names were mostly male in early years but later became mostly female?
% And vice-versa?
%
% Method:
%  1) Load all years of SSA data from the "names" folder.
%  2) Compute "male share" = M / (M+F) for each (name, year).
%  3) Compare early vs late windows of each name's timeline.
%  4) Report names that flipped from ~80% M to ~20% M, or opposite.
%
% Parameters (tuneable at the top of code):
%   K = min #years in early and late windows (default 5)
%   overall_min_total = min total births across all years (default 5000)
%   min_year_count = min births in a year for that name (default 50)
%
% Example names that often show transitions: Leslie, Ashley, Kelly.

clear; clc; close all;

dataFolder = "names";

%% Parameters
K = 5;                   % #years in early and late windows
overall_min_total = 5000;% min total births overall for the name
min_year_count = 50;     % ignore tiny year-slices

%% Step 1 — Load all files
files = dir(fullfile(dataFolder, "yob*.txt"));
assert(~isempty(files), "No SSA files found in ./names");
years_all = sort(arrayfun(@(f) sscanf(f.name, "yob%4d.txt"), files));

C = cell(numel(years_all),1);
for i = 1:numel(years_all)
    y = years_all(i);
    fn = fullfile(dataFolder, sprintf("yob%d.txt", y));
    T = readtable(fn, FileType="text", Delimiter=",", ReadVariableNames=false);
    T.Properties.VariableNames = ["name","sex","count"];
    T.name = string(T.name); T.sex = string(T.sex); T.count = double(T.count);
    T.year = repmat(y, height(T), 1);
    C{i} = T;
end
D = vertcat(C{:});  % big table

%% Step 2 — Aggregate to (name, year, sex)
G = groupsummary(D, ["name","year","sex"], "sum", "count");
G.Properties.VariableNames = ["name","year","sex","GroupCount","count"];
G = removevars(G,"GroupCount");

%% Step 3 — Pivot to wide form
W = unstack(G, "count", "sex");  % → columns F and M
if ~ismember("F", W.Properties.VariableNames), W.F = zeros(height(W),1); end
if ~ismember("M", W.Properties.VariableNames), W.M = zeros(height(W),1); end
W = sortrows(W, ["name","year"]);
W.F(isnan(W.F)) = 0; W.M(isnan(W.M)) = 0;
W.total = W.F + W.M;

%% Step 4 — Compute male share
W.male_share = zeros(height(W),1);
nz = W.total > 0;
W.male_share(nz) = W.M(nz) ./ W.total(nz);

%% Step 5 — Filter names
% Drop very tiny year-slices
W_use = W(W.total >= min_year_count, :);

% Overall totals per name
overall = groupsummary(W, "name", "sum", "total");
overall.Properties.VariableNames(end) = "overall_total";

W_use = innerjoin(W_use, overall, "Keys", "name");
W_use = W_use(W_use.overall_total >= overall_min_total, :);

names_list = unique(W_use.name);

%% Step 6 — Scan each name for transitions
trans_M_to_F = [];
trans_F_to_M = [];

for i = 1:numel(names_list)
    nm = names_list(i);
    S = W_use(W_use.name==nm, :);
    if height(S) < 2*K, continue; end

    S = sortrows(S,"year");
    early = S(1:K, :); late = S(end-K+1:end, :);
    early_avg = mean(early.male_share);
    late_avg  = mean(late.male_share);

    if early_avg >= 0.8 && late_avg <= 0.2
        row = table(nm, early.year(1), late.year(end), early_avg, late_avg, ...
                    sum(S.total), 'VariableNames', ...
                    ["name","early_start","late_end","early_mshare","late_mshare","overall_total"]);
        trans_M_to_F = [trans_M_to_F; row]; %#ok<AGROW>
    elseif early_avg <= 0.2 && late_avg >= 0.8
        row = table(nm, early.year(1), late.year(end), early_avg, late_avg, ...
                    sum(S.total), 'VariableNames', ...
                    ["name","early_start","late_end","early_mshare","late_mshare","overall_total"]);
        trans_F_to_M = [trans_F_to_M; row]; %#ok<AGROW>
    end
end

trans_M_to_F = sortrows(trans_M_to_F,"overall_total","descend");
trans_F_to_M = sortrows(trans_F_to_M,"overall_total","descend");

%% Step 7 — Display results
disp("===== Transition M→F (early male, late female) =====");
if isempty(trans_M_to_F)
    disp("None found with current thresholds.");
else
    disp(head(trans_M_to_F, 20))
end

disp("===== Transition F→M (early female, late male) =====");
if isempty(trans_F_to_M)
    disp("None found with current thresholds.");
else
    disp(head(trans_F_to_M, 20))
end

