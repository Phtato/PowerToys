# Offline English–Chinese translation

To include the optional [ECDICT](https://github.com/skywind3000/ECDICT) dictionary,
run the following command from the repository root before building Command Palette.

```powershell
git submodule update --init --depth 1 -- deps/ECDICT
```

Use Python 3.9 or later on PATH as `python`. The build reads only the CSV and
license from the pinned checkout. It uses the Python standard library to create
the index in the intermediate directory and copies it to `EnglishChinese` next to
the application. To build offline from an existing copy, set the MSBuild property
`CmdPalDictionaryRoot` to the directory containing `ecdict.csv` and `LICENSE`.

A clean build without dictionary data still works. An existing `EnglishChinese`
index in the Command Palette profile is used if no bundled index is available.

Type an English word or phrase directly in the home search box. Select the
definition and press Enter to copy it. Window switching remains the first action
when an open window matches.
