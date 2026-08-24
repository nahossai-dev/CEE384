%% BABY NAMES BASICS — Loops, If, Print, Plot (Beginner)
% Goal: learn the building blocks (disp/print, if, for, plot)
% using the SSA baby-names files: names/yobYYYY.txt (no header)
% Columns: name, sex(M/F), count
%
% How to use: Click into a PART and press "Run Section".
% Keep it simple; edit small things and re-run to see what changes.
%
% Assumptions:
%   - The folder "names" sits next to this script
%   - Files look like yob1880.txt, yob1881.txt, ...
%
% Copyright: CC BY 4.0

%% What do these do? 
clear; clc; close all; 


%% PART 0 — Load ONE small file and PRINT things (disp)
% We'll start with a single year so it's not scary.

dataFolder = "names";
oneYear = 1990;  % Try changing to 2000 or 2015
oneFile = fullfile(dataFolder, sprintf("yob%d.txt", oneYear));

% Read one file (no header, comma-delimited)
T = readtable(oneFile, FileType="text", Delimiter=",", ReadVariableNames=false);
T.Properties.VariableNames = ["name","sex","count"];  % give simple headers
T.name  = string(T.name);   % friendlier text type
T.sex   = string(T.sex);    % keep as string for beginners
T.count = double(T.count);

% PRINT (disp) a few basics
disp("----- BASIC INFO -----");
disp("You loaded year: " + oneYear);
disp("How many rows? " + height(T));
disp("First 5 rows look like:");
disp(T(1:5, :))

% Try it:
% 1) Change oneYear above and run just this section.
% 2) Add another disp line that prints the 10th row only.

%% PART 1 — IF statement: check one row and tell us about it
rowIndex = 3;                % Try different small numbers (e.g., 1, 20, 100)
theRow = T(rowIndex, :);

disp("----- CHECK ONE ROW -----");
disp(theRow)

% If the name is a girl (sex == "F"), print a message; otherwise print boy.
if theRow.sex == "F"
    disp(theRow.name + " is tagged as Female in " + oneYear);
else
    disp(theRow.name + " is tagged as Male in " + oneYear);
end

% Try it:
% 1) Change rowIndex and re-run.
% 2) Add an extra check: if count is greater than 10,000, print "very popular!"

%% PART 2 — FOR loop over a TINY slice: count how many girls in first 50 rows
n = 10;                         % keep small to see the idea
n = min(n, height(T));          % safety if file is short
girlsCount = 0;

disp("----- LOOP DEMO (first " + n + " rows) -----");
for i = 1:n
    % Look at the 'sex' and update a counter
    if T.sex(i) == "F"
        girlsCount = girlsCount + 1;
    end

    % Print a tiny progress every 10 rows (so it doesn't spam too much)
    if mod(i,10) == 0
        disp("Checked rows 1 to " + i)
    end
end
disp("Girls in first " + n + " rows: " + girlsCount);

% Try it:
% 1) Change n to 100 or 200 and see the counter change.
% 2) Make a second counter for boys (hint: else or another if).

%% PART 3 — Loop to find ONE name’s counts across a FEW years
% Here we demonstrate looping across files (years) in a gentle way.
myName = "Olivia";             % Try your first name here
yearsToCheck = 1990:1995;    % keep it short for now
counts = zeros(size(yearsToCheck));  % store total counts for myName (both sexes)

disp("----- NAME TREND (small years) -----");
for k = 1:numel(yearsToCheck)
    y = yearsToCheck(k);
    fn = fullfile(dataFolder, sprintf("yob%d.txt", y));
    Tk = readtable(fn, FileType="text", Delimiter=",", ReadVariableNames=false);
    Tk.Properties.VariableNames = ["name","sex","count"];
    Tk.name = string(Tk.name); Tk.sex = string(Tk.sex); Tk.count = double(Tk.count);

    % Exact match (case-sensitive for now)
    thisNameRows = Tk(Tk.name == myName, :);

    % Sum across both M and F
    if ~isempty(thisNameRows)
        counts(k) = sum(thisNameRows.count);
    else
        counts(k) = 0;
    end
end

% Print the (year, count) table
yearCountTable = table(yearsToCheck', counts', 'VariableNames', ["year","count"]);
disp(yearCountTable)

% Try it:
% 1) Change years to cover all dataset


%% PART 4 — Plot that tiny trend
figure; 
plot(yearsToCheck, counts, "-o", "LineWidth", 1.5);
title("Total babies named '" + myName + "' (all sexes)");
xlabel("Year"); ylabel("Count");
grid on;

% Try it:
% 1) Add 'hold on' and plot a second name on the same figure.
% 2) Turn on a log scale for y: set(gca, "YScale", "log")

%% PART 5 — Separate M vs F for one year and PLOT top 10 bars
% Pay attention to category filtering + simple bar chart.

yPick = 2025;   % pick a year you loaded
fn = fullfile(dataFolder, sprintf("yob%d.txt", yPick));
Tk = readtable(fn, FileType="text", Delimiter=",", ReadVariableNames=false);
Tk.Properties.VariableNames = ["name","sex","count"];
Tk.name = string(Tk.name); Tk.sex = string(Tk.sex); Tk.count = double(Tk.count);

% Get top 10 girls and top 10 boys by count (simple manual steps)
girlsRows = Tk(Tk.sex=="F", :);
boysRows  = Tk(Tk.sex=="M", :);

% Sort (largest first)
girlsRows = sortrows(girlsRows, "count", "descend");
boysRows  = sortrows(boysRows,  "count", "descend");

topG = girlsRows(1:10, :);
topB = boysRows(1:10, :);

% Bar charts (horizontal so names are readable)
figure; 
subplot(1,2,1);
barh(categorical(topG.name), topG.count); 
% barh(reordercats(categorical(topG.name), string(topG.name)),topG.count);
set(gca, "YDir", "reverse");
title("Top 10 Girls - " + yPick);
xlabel("Count"); grid on;

subplot(1,2,2);
barh(categorical(topB.name), topB.count);
set(gca, "YDir", "reverse");
title("Top 10 Boys - " + yPick);
xlabel("Count"); grid on;

% Try it:
% 1) Change yPick and re-run. Which names move up/down?
% 2) Change the 10 to 5 or 15.
% 3) Can we change the order of plots so the most common name is at the
% top?

%% PART 6 — (Optional) “if” with thresholds for popularity labels
% Add a little logic to label how popular a name is in yPick.

target = "Olivia";  % pick a name that exists in yPick
rows = Tk(Tk.name==target, :);
totalCount = sum(rows.count);  % both sexes

if totalCount > 20000
    label = "SUPER popular";
elseif totalCount > 5000
    label = "Popular";
elseif totalCount > 1000
    label = "Somewhat common";
else
    label = "Less common";
end

disp("In " + yPick + ", " + target + " total count = " + totalCount + " → " + label);

% Try it:
% 1) Change the thresholds to be stricter or looser.
% 2) Change the target name and see how the label changes.



%% PART 7 — FINAL PROBLEM: How has YOUR name done over the years?
% Goal: Loop across ALL available years and see your name's trend.
% What to do: Change 'yourName' and run this section.

yourName = "Nabhan";     % ← Change to your first name (e.g., "Olivia", "Liam")

% 1) Discover all years we have (no hard-coding).
files = dir(fullfile(dataFolder, "yob*.txt"));
assert(~isempty(files), "No SSA files found in ./names")
years = 1880:2024;
% years = sort(arrayfun(@(f) sscanf(f.name, "yob%4d.txt"), files));

% 2) Make empty storage for results.
totalCount   = zeros(size(years));   % all sexes combined
femaleCount  = zeros(size(years));
maleCount    = zeros(size(years));
femaleTotalBirths = zeros(size(years));  % totals per year (for %)
maleTotalBirths   = zeros(size(years));

% 3) Loop over years, read file, and grab the numbers.
for k = 1:numel(years)
    y  = years(k);
    fn = fullfile(dataFolder, sprintf("yob%d.txt", y));
    T  = readtable(fn, FileType="text", Delimiter=",", ReadVariableNames=false);
    T.Properties.VariableNames = ["name","sex","count"];
    T.name = string(T.name); T.sex = string(T.sex); T.count = double(T.count);

    % Case-insensitive match on name
    rowsAny = T(lower(T.name) == lower(yourName), :);
    totalCount(k)  = sum(rowsAny.count);

    rowsF = rowsAny(rowsAny.sex=="F", :);
    rowsM = rowsAny(rowsAny.sex=="M", :);
    femaleCount(k) = sum(rowsF.count);
    maleCount(k)   = sum(rowsM.count);

    % Keep yearly totals by gender (for % plots later)
    femaleTotalBirths(k) = sum(T.count(T.sex=="F"));
    maleTotalBirths(k)   = sum(T.count(T.sex=="M"));
end

% 4) Show a quick summary table
result = table(years(:), totalCount(:), femaleCount(:), maleCount(:), ...
               'VariableNames', ["year","total","female","male"]);
disp("----- Your name over time (counts) -----");
disp(result(1:min(5,height(result)), :))            % first few
disp(result(max(1,end-4):end, :))                   % last few

% 5) Plot: total counts over time
figure("Name","Your Name — Total Count"); 
plot(years, totalCount, "-o", "LineWidth", 1.5);
title("Total babies named '" + yourName + "' (all sexes)");
xlabel("Year"); ylabel("Count"); grid on;
% Try: set(gca, "YScale", "log")

% 6) Plot: female vs male lines (counts)
figure("Name","Your Name — By Sex (Counts)"); hold on;
plot(years, femaleCount, "-s", "LineWidth", 1.5, "DisplayName","Female");
plot(years, maleCount,   "-^", "LineWidth", 1.5, "DisplayName","Male");
title("'" + yourName + "' by sex (counts)");
xlabel("Year"); ylabel("Count"); grid on; legend; hold off;
% Try: set(gca, "YScale", "log")


% 7) (Optional) Plot: percentage of births (per gender)
femalePct = 100 * femaleCount ./ max(femaleTotalBirths, 1);  % avoid divide-by-zero
malePct   = 100 * maleCount   ./ max(maleTotalBirths,   1);

figure("Name","Your Name — By Sex (% of births)"); hold on;
plot(years, femalePct, "-s", "LineWidth", 1.5, "DisplayName","Female %");
plot(years, malePct,   "-^", "LineWidth", 1.5, "DisplayName","Male %");
title("'" + yourName + "' by sex (% of births)");
xlabel("Year"); ylabel("Percent of births"); grid on; legend; hold off;

% What does hold on, and hold off do?
% When in as new figure made?
