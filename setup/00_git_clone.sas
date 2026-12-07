/*--------------------------------------------------------------
  00_git_clone.sas - clone a workshop repository into HOME.
  If the target directory already exists it is left unchanged,
  so the program is safe to rerun.
--------------------------------------------------------------*/
%let repoUrl  = https://github.com/paulvanmol/opensource-integration/;
%let repoPath = %sysget(HOME)/opensource-integration;

%if %sysfunc(fileexist(&repoPath)) %then %do;
    %put NOTE: Repository directory already exists:;
    %put NOTE- &repoPath;
    %put NOTE: Existing repository will not be overwritten.;
%end;
%else %do;
    options dlcreatedir;
    libname repo "&repoPath";
    libname repo clear;
    options nodlcreatedir;
    data _null_;
        rc = git_clone("&repoUrl", "&repoPath");
        if rc = 0 then put "NOTE: Repository successfully cloned.";
        else put "ERROR: Repository could not be cloned. Return code=" rc;
    run;
%end;
