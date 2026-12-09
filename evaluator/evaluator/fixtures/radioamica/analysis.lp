% Generic rule-base analyzer.
% The preceding __base64__ Encode ingredient supplies catalog rules and the
% schema-specific virtual-record constructor. Input contains facts only.

input_revision_count(N) :- N = #count { ID : catalog_input_id(ID) }.
program_revision_count(N) :- N = #count { ID : catalog_program_id(ID) }.
check_revision_count(N) :- N = #count { ID : catalog_check_id(ID) }.
syntax_status_count(N) :- N = #count { Status : catalog_check("syntactic_assumptions", Status) }.

catalog_bundle_issue("missing_input_revision") :- input_revision_count(0).
catalog_bundle_issue("multiple_input_revisions") :- input_revision_count(N), N > 1.
catalog_bundle_issue("missing_program_revision") :- program_revision_count(0).
catalog_bundle_issue("multiple_program_revisions") :- program_revision_count(N), N > 1.
catalog_bundle_issue("missing_check_revision") :- check_revision_count(0).
catalog_bundle_issue("multiple_check_revisions") :- check_revision_count(N), N > 1.
catalog_bundle_issue("input_program_revision_mismatch") :- catalog_input_id(I), catalog_program_id(P), I != P.
catalog_bundle_issue("input_check_revision_mismatch") :- catalog_input_id(I), catalog_check_id(C), I != C.
catalog_bundle_issue("program_check_revision_mismatch") :- catalog_program_id(P), catalog_check_id(C), P != C.
catalog_bundle_issue("missing_syntax_assumption_check") :- syntax_status_count(0).
catalog_bundle_issue("multiple_syntax_assumption_checks") :- syntax_status_count(N), N > 1.
catalog_bundle_issue("syntax_assumptions_not_satisfied") :- catalog_check("syntactic_assumptions", Status), Status != "satisfied".

catalog_metadata_issue("orphan_declared_rule", C, "") :- alert_field(C, F), not alert_rule(C).
catalog_metadata_issue("orphan_syntactic_rule", C, "") :- syntactic_field(C, F), not alert_rule(C).
catalog_metadata_issue("unknown_declared_field", F, C) :- alert_field(C, F), not field(F).
catalog_metadata_issue("unknown_syntactic_field", F, C) :- syntactic_field(C, F), not field(F).
field_has_domain(F) :- dom(F, V).
catalog_metadata_issue("missing_domain", F, "") :- field(F), not field_has_domain(F).
catalog_metadata_issue("domain_for_unknown_field", F, "") :- dom(F, V), not field(F).
catalog_metadata_issue("orphan_alert_description", C, "") :- alert_description(C, D), not alert_rule(C).
catalog_metadata_issue("orphan_alert_severity", C, "") :- alert_severity(C, S), not alert_rule(C).
alert_description_count(C, N) :- alert_rule(C), N = #count { D : alert_description(C, D) }.
alert_severity_count(C, N) :- alert_rule(C), N = #count { S : alert_severity(C, S) }.
catalog_metadata_issue("multiple_alert_descriptions", C, "") :- alert_description_count(C, N), N > 1.
catalog_metadata_issue("multiple_alert_severities", C, "") :- alert_severity_count(C, N), N > 1.

catalog_metadata_blocked :- catalog_metadata_issue(Issue, Item, Context).
catalog_bundle_blocked :- catalog_bundle_issue(Issue).
catalog_bundle_blocked :- catalog_metadata_blocked.
program_revision_current :- catalog_input_id(ID), catalog_program_id(ID), input_revision_count(1), program_revision_count(1).
syntax_attestation_current :- catalog_input_id(ID), catalog_check_id(ID), input_revision_count(1), check_revision_count(1), syntax_status_count(1), catalog_check("syntactic_assumptions", "satisfied").
catalog_bundle_ready :- program_revision_current, syntax_attestation_current, not catalog_metadata_blocked.

% Optional catalog labels; fall back to the rule code and unspecified severity.
rule_description(C, D) :- catalog_bundle_ready, alert_rule(C), alert_description(C, D), alert_description_count(C, 1).
rule_description(C, C) :- catalog_bundle_ready, alert_rule(C), alert_description_count(C, 0).
rule_severity(C, S) :- catalog_bundle_ready, alert_rule(C), alert_severity(C, S), alert_severity_count(C, 1).
rule_severity(C, "unspecified") :- catalog_bundle_ready, alert_rule(C), alert_severity_count(C, 0).

report_check("program_revision", "matched") :- program_revision_current.
report_check("program_revision", "mismatch_or_missing") :- not program_revision_current.
report_check("syntax_attestation", "current") :- syntax_attestation_current.
report_check("syntax_attestation", "stale_or_missing") :- not syntax_attestation_current.
report_check("metadata_consistency", "satisfied") :- not catalog_metadata_blocked.
report_check("metadata_consistency", "failed") :- catalog_metadata_blocked.
report_check("analysis_readiness", "ready") :- catalog_bundle_ready.
report_check("analysis_readiness", "blocked") :- catalog_bundle_blocked.

all :- catalog_bundle_ready.

default(F,V) :- field(F), V = #min { W : dom(F,W) }.

question(Q) :- ask(Q), catalog_bundle_ready.
question(sat(C)) :- all, alert_rule(C).
question(imp(A,B)) :- all, alert_rule(A), alert_rule(B), A != B.
question(exc(A,B)) :- all, alert_rule(A), alert_rule(B), A < B.
question(rel(C,F)) :- all, alert_field(C,F).

involves(sat(C),C) :- question(sat(C)).
involves(imp(A,B),A) :- question(imp(A,B)).
involves(imp(A,B),B) :- question(imp(A,B)).
involves(exc(A,B),A) :- question(exc(A,B)).
involves(exc(A,B),B) :- question(exc(A,B)).
involves(rel(C,F),C) :- question(rel(C,F)).

varies(Q,F) :- involves(Q,C), syntactic_field(C,F).
1 { val(Q,F,V) : dom(F,V) } 1 :- varies(Q,F).
val(Q,F,V) :- question(Q), field(F), not varies(Q,F), default(F,V).
val(alt(C,F),G,V) :- question(rel(C,F)), val(rel(C,F),G,V), G != F.
1 { val(alt(C,F),F,V) : dom(F,V) } 1 :- question(rel(C,F)).
vp(Q) :- question(Q).
vp(alt(C,F)) :- question(rel(C,F)).

w(sat(C)) :- question(sat(C)), alert(sat(C),C).
w(imp(A,B)) :- question(imp(A,B)), alert(imp(A,B),A), not alert(imp(A,B),B).
w(exc(A,B)) :- question(exc(A,B)), alert(exc(A,B),A), alert(exc(A,B),B).
w(rel(C,F)) :- question(rel(C,F)), alert(rel(C,F),C), not alert(alt(C,F),C).

% Concrete virtual-record witnesses for the separate details view.
catalog_witness("alert_witness", C, "", F, V, "alert_triggers") :-
    w(sat(C)), val(sat(C), F, V).
catalog_witness("implication_counterexample", A, B, F, V, "A_triggers_B_does_not") :-
    w(imp(A,B)), val(imp(A,B), F, V).
catalog_witness("coactivation", A, B, F, V, "both_alerts_trigger") :-
    w(exc(A,B)), val(exc(A,B), F, V).

#maximize { 1,Q : w(Q) }.

rule_readset(C,"declared",F) :- catalog_bundle_ready, alert_field(C,F).
rule_readset(C,"syntactic",F) :- catalog_bundle_ready, syntactic_field(C,F).
readset_issue(C,F,"syntactic_but_undeclared") :- catalog_bundle_ready, syntactic_field(C,F), not alert_field(C,F).
readset_issue(C,F,"declared_but_not_syntactic") :- catalog_bundle_ready, alert_field(C,F), not syntactic_field(C,F).
readset_issue(C,F,"declared_but_semantically_irrelevant") :- catalog_bundle_ready, alert_field(C,F), not w(rel(C,F)).

readset_unsound(C) :- readset_issue(C,F,"syntactic_but_undeclared").
readset_not_tight(C) :- readset_issue(C,F,"declared_but_semantically_irrelevant").
readset_soundness(C,"sound") :- catalog_bundle_ready, alert_rule(C), not readset_unsound(C).
readset_soundness(C,"unsound") :- catalog_bundle_ready, readset_unsound(C).
readset_tightness(C,"tight") :- catalog_bundle_ready, alert_rule(C), not readset_not_tight(C).
readset_tightness(C,"not_tight") :- catalog_bundle_ready, readset_not_tight(C).
readset_exactness(C,"exact") :- catalog_bundle_ready, readset_soundness(C,"sound"), readset_tightness(C,"tight").
readset_exactness(C,"not_exact") :- catalog_bundle_ready, readset_unsound(C).
readset_exactness(C,"not_exact") :- catalog_bundle_ready, readset_not_tight(C).

rule_status(C,"satisfiable") :- catalog_bundle_ready, alert_rule(C), w(sat(C)).
rule_status(C,"unsatisfiable") :- catalog_bundle_ready, alert_rule(C), not w(sat(C)).

entails(A,B) :- catalog_bundle_ready, alert_rule(A), alert_rule(B), A != B, not w(imp(A,B)).
co_pair(A,B) :- catalog_bundle_ready, alert_rule(A), alert_rule(B), A < B.
exclusive(A,B) :- catalog_bundle_ready, co_pair(A,B), not w(exc(A,B)).

pair_implied(A,B) :- catalog_bundle_ready, co_pair(A,B), entails(A,B).
pair_implied(A,B) :- catalog_bundle_ready, co_pair(A,B), entails(B,A).
pair_equivalent(A,B) :- catalog_bundle_ready, co_pair(A,B), entails(A,B), entails(B,A).
pair_label(A,B,"equivalent") :- catalog_bundle_ready, pair_equivalent(A,B).
pair_label(A,B,"implied") :- catalog_bundle_ready, pair_implied(A,B), not pair_equivalent(A,B).
pair_label(A,B,"exclusive") :- catalog_bundle_ready, exclusive(A,B), not pair_implied(A,B).
pair_label(A,B,"contingent") :- catalog_bundle_ready, co_pair(A,B), not pair_implied(A,B), not exclusive(A,B).

report_warning(C,W) :- catalog_warning(C,W).
report_warning("bundle",Issue) :- catalog_bundle_issue(Issue).
report_warning("metadata",Issue) :- catalog_metadata_issue(Issue,Item,Context).
readset_soundness_failed :- readset_unsound(C).
report_check("readset_soundness","computed_satisfied") :- catalog_bundle_ready, not readset_soundness_failed.
report_check("readset_soundness","computed_failed") :- catalog_bundle_ready, readset_soundness_failed.
report_provenance(Source) :- analysis_provenance(Source).

rule_overview_row(C, Description, Severity, Status, Sound, Tight, Exact) :-
    catalog_bundle_ready,
    alert_rule(C),
    rule_description(C, Description),
    rule_severity(C, Severity),
    rule_status(C, Status),
    readset_soundness(C, Sound),
    readset_tightness(C, Tight),
    readset_exactness(C, Exact).

report_metric("Total alert rules", N) :-
    catalog_bundle_ready,
    N = #count { C : alert_rule(C) }.
report_metric("Satisfiable alerts", N) :-
    catalog_bundle_ready,
    N = #count { C : rule_status(C, "satisfiable") }.
report_metric("Exact read-sets", N) :-
    catalog_bundle_ready,
    N = #count { C : readset_exactness(C, "exact") }.
report_metric("One-way implication pairs", N) :-
    catalog_bundle_ready,
    N = #count { A, B : pair_label(A, B, "implied") }.
report_metric("Equivalent pairs", N) :-
    catalog_bundle_ready,
    N = #count { A, B : pair_label(A, B, "equivalent") }.
report_metric("Exclusive pairs", N) :-
    catalog_bundle_ready,
    N = #count { A, B : pair_label(A, B, "exclusive") }.

#show rule_readset/3.
#show readset_issue/3.
#show readset_soundness/2.
#show readset_tightness/2.
#show readset_exactness/2.
#show rule_status/2.
#show catalog_witness/6.
#show entails/2.
#show exclusive/2.
#show co_pair/2.
#show pair_label/3.
#show report_warning/2.
#show report_check/2.
#show report_provenance/1.

% --- GRAPH OUTPUT: COLLAPSED EQUIVALENCE CLASSES AND TRANSITIVE REDUCTION ---
pair_equivalent_member(A,B) :- pair_equivalent(A,B).
pair_equivalent_member(B,A) :- pair_equivalent(A,B).
smaller_equivalent(C) :- pair_equivalent_member(C,R), R < C.
equivalence_rep(C,C) :- catalog_bundle_ready, alert_rule(C), not smaller_equivalent(C).
equivalence_rep(C,R) :-
    catalog_bundle_ready,
    pair_equivalent_member(C,R),
    R < C,
    not smaller_equivalent(R).

implication_class_edge(RA,RB) :-
    catalog_bundle_ready,
    entails(A,B),
    equivalence_rep(A,RA),
    equivalence_rep(B,RB),
    RA != RB.
multi_step_implication(A,B) :- implication_class_edge(A,C), implication_class_edge(C,B).
multi_step_implication(A,B) :- multi_step_implication(A,C), implication_class_edge(C,B).
transitive_implication_edge(A,B) :-
    implication_class_edge(A,B),
    multi_step_implication(A,B).

class_exclusive_edge(RA,RB) :-
    exclusive(A,B),
    equivalence_rep(A,RA),
    equivalence_rep(B,RB),
    RA < RB.
class_exclusive_edge(RB,RA) :-
    exclusive(A,B),
    equivalence_rep(A,RA),
    equivalence_rep(B,RB),
    RB < RA.

__graph__(node(Rep), label(Rep), color(lightblue)) :-
    catalog_bundle_ready,
    equivalence_rep(Code,Rep).
__graph__(link(A,B), directed, label("Entails"), color(red)) :-
    implication_class_edge(A,B),
    not transitive_implication_edge(A,B).
__graph__(link(A,B), undirected, label("Exclusive"), color(orange)) :-
    class_exclusive_edge(A,B).

#show __graph__/3.
#show __graph__/4.

% Display helpers for exact catalog results.
readset_report_row(C, Kind, F, Sound, Tight, Exact, "") :-
    rule_readset(C, Kind, F),
    readset_soundness(C, Sound),
    readset_tightness(C, Tight),
    readset_exactness(C, Exact).
readset_report_row(C, "issue", F, "", "", "", Issue) :-
    readset_issue(C, F, Issue).

declared_readset_count(C, N) :-
    catalog_bundle_ready, alert_rule(C),
    N = #count { F : rule_readset(C, "declared", F) }.
syntactic_readset_count(C, N) :-
    catalog_bundle_ready, alert_rule(C),
    N = #count { F : rule_readset(C, "syntactic", F) }.
readset_issue_count(C, N) :-
    catalog_bundle_ready, alert_rule(C),
    N = #count { F, Issue : readset_issue(C, F, Issue) }.

readset_report_row(C, "declared", "(none)", Sound, Tight, Exact, "") :-
    declared_readset_count(C, 0),
    readset_soundness(C, Sound),
    readset_tightness(C, Tight),
    readset_exactness(C, Exact).
readset_report_row(C, "syntactic", "(none)", Sound, Tight, Exact, "") :-
    syntactic_readset_count(C, 0),
    readset_soundness(C, Sound),
    readset_tightness(C, Tight),
    readset_exactness(C, Exact).
readset_report_row(C, "issue", "", "", "", "", "None") :-
    readset_issue_count(C, 0).

catalog_report_row("Check", Name, Status) :- report_check(Name, Status).
catalog_report_row("Bundle", "Input revision", ID) :- catalog_input_id(ID).
catalog_report_row("Bundle", "Program revision", ID) :- catalog_program_id(ID).
catalog_report_row("Bundle", "Check revision", ID) :- catalog_check_id(ID).
catalog_report_row("Bundle issue", Issue, "Update the program and generated metadata together") :- catalog_bundle_issue(Issue).
catalog_report_row("Metadata issue", Issue, Item) :- catalog_metadata_issue(Issue,Item,Context).
catalog_report_row("Metadata context", Issue, Context) :- catalog_metadata_issue(Issue,Item,Context), Context != "".
catalog_report_row("Warning", Code, Warning) :- report_warning(Code, Warning).
catalog_report_row("Provenance", "Analysis source", Source) :- report_provenance(Source).
catalog_report_row("Metric", Metric, Count) :- report_metric(Metric, Count).

#show readset_report_row/7.
#show rule_overview_row/7.
#show catalog_report_row/3.

