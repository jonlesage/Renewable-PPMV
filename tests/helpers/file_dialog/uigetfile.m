function [fileName, pathName] = uigetfile(varargin)
% Replace only the interactive dialog; spreadsheet parsing remains real.
selection = getappdata(0, 'RenewablePPMVTestFileDialog');
assert(iscell(selection) && numel(selection) == 2, ...
    'RenewablePPMV:MissingTestSelection', 'Set the test dialog selection first.');
fileName = selection{1};
pathName = selection{2};
end
