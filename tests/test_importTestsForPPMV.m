function tests = test_importTestsForPPMV
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
testFolder = fileparts(mfilename('fullpath'));
repoFolder = fileparts(testFolder);
dataFolder = fullfile(repoFolder, '3_Renewable_PPMV');
testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
    fullfile(dataFolder, 'PPMV_Tools', 'Data_ExperimentImport')));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
    fullfile(testFolder, 'helpers', 'file_dialog')));
testCase.applyFixture(matlab.unittest.fixtures.CurrentFolderFixture(testFolder));
testCase.TestData.FileName = 'SolarInverter_TestData.xlsx';
testCase.TestData.DataFolder = dataFolder;
testCase.TestData.Expected = importTestsForPPMV( ...
    fullfile(dataFolder, testCase.TestData.FileName));
end

function teardown(~)
if isappdata(0, 'RenewablePPMVTestFileDialog')
    rmappdata(0, 'RenewablePPMVTestFileDialog');
end
end

function testExplicitPathImportsAllEvents(testCase)
events = testCase.TestData.Expected;
testCase.verifyEqual(numel(events), 3);
testCase.verifyEqual(cellfun(@height, events), [2701 3301 201]);
testCase.verifyEqual(cellfun(@(event) event.Properties.Description, ...
    events, 'UniformOutput', false), {'Pref_Step', 'Vref_Step', 'GridFault'});
for k = 1:numel(events)
    testCase.verifyEqual(events{k}.Properties.VariableNames, ...
        {'Time', 'Pref', 'Vref', 'Pact', 'Qact', 'Vact', 'Fact'});
    testCase.verifyTrue(all(isfinite(events{k}{:,:}), 'all'));
    testCase.verifyEqual(events{k}.Time(1:2), [0; 0.05], 'AbsTol', 1e-12);
end
end

function testSelectedWorkbookOutsideCurrentFolder(testCase)
testCase.assertNotEqual(pwd, testCase.TestData.DataFolder);
testCase.assertFalse(isfile(testCase.TestData.FileName));
setappdata(0, 'RenewablePPMVTestFileDialog', ...
    {testCase.TestData.FileName, testCase.TestData.DataFolder});

actual = importTestsForPPMV;

testCase.verifyEqual(actual, testCase.TestData.Expected);
for k = 1:numel(actual)
    testCase.verifyEqual(actual{k}.Properties.Description, ...
        testCase.TestData.Expected{k}.Properties.Description);
end
end

function testCancelledSelectionReturnsNoEvents(testCase)
setappdata(0, 'RenewablePPMVTestFileDialog', {0, 0});
testCase.verifyEqual(importTestsForPPMV, {});
end
