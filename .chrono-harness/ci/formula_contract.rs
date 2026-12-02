use vstd::prelude::*;
use vstd::string::StringExecFns;

verus! {
    pub fn formula_source() -> &'static str {
        include_str!("../../Formula/gh-app.rb")
    }

    pub fn ruby_check_source() -> &'static str {
        include_str!("check-formula.rb")
    }

    /// Model the release value passed to make and expected from the binary.
    /// The Ruby check exercises both uses against the bound formula.
    pub fn release_arguments(version: &str) -> (arguments: (String, String))
        ensures
            arguments.1@ == "v"@ + version@,
            arguments.0@ == "VERSION="@ + arguments.1@,
    {
        let mut release = "v".to_string();
        release.append(version);
        let mut make_arg = "VERSION=".to_string();
        make_arg.append(release.as_str());
        (make_arg, release)
    }
}
