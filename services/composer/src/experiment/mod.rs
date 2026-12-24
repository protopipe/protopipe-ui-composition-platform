mod apply;
mod assign;
mod config;

use actix_web::{cookie::Cookie, web, HttpRequest, HttpResponse};

use crate::page;
use crate::AppState;

pub use apply::RfaReplacement;
#[allow(unused_imports)]
pub use config::{
    ExperimentConfig, ExperimentConfigDto, ExperimentScope, PageOverrides, PageOverridesDto,
    RfaOverride, Variant, VariantDto,
};

pub struct ResolvedPageConfig {
    pub page_config: page::PageConfig,
    pub rfa_replacements: Vec<RfaReplacement>,
    pub assignment_cookies: Vec<Cookie<'static>>,
}

pub struct ResolvedSubmitRouteConfig {
    pub submit_route_config: page::SubmitRouteConfig,
    pub assignment_cookie: Option<Cookie<'static>>,
}

pub enum ResolvedRouteConfig {
    Page(ResolvedPageConfig),
    Submit(ResolvedSubmitRouteConfig),
}

pub fn resolve_route_config(
    state: &web::Data<AppState>,
    req: &HttpRequest,
) -> Option<ResolvedRouteConfig> {
    let request_target = page::request_target(req.path(), req.query_string());
    let route_config =
        page::resolve_route_for_method(state, req.method().as_str(), &request_target)?;

    match route_config {
        page::ComposerRoute::Page(page_config) => Some(ResolvedRouteConfig::Page(
            resolve_page_experiments(state, req, page_config),
        )),
        page::ComposerRoute::Submit(submit_route_config) => {
            Some(ResolvedRouteConfig::Submit(ResolvedSubmitRouteConfig {
                submit_route_config,
                assignment_cookie: None,
            }))
        }
    }
}

fn resolve_page_experiments(
    state: &web::Data<AppState>,
    req: &HttpRequest,
    mut page_config: page::PageConfig,
) -> ResolvedPageConfig {
    let mut rfa_replacements = Vec::new();
    let original_rfa = page_config.rfa.clone();
    let original_page = page_config.clone();
    let mut assignment_cookies = Vec::new();
    let mut root_rfa = None;
    let mut experiments: Vec<_> = state.experiments.lock().unwrap().values().cloned().collect();
    experiments.sort_by(|left, right| {
        scope_specificity(&left.scope)
            .cmp(&scope_specificity(&right.scope))
            .then_with(|| left.id.cmp(&right.id))
    });
    for experiment in &experiments {
        let cookie_name = assign::experiment_cookie_name(&experiment.id);

        if assign::should_delete_experiment_cookie(req, &cookie_name) {
            assignment_cookies.push(assign::expire_experiment_cookie(&cookie_name));
            continue;
        }

        if !assign::experiment_applies_to_request(experiment, req, &original_page) {
            continue;
        }

        if let Some(assignment) = assign::determine_variant(experiment, req, &cookie_name) {
            page_config.rfa = original_rfa.clone();
            apply::apply_overrides(
                &mut page_config,
                &mut rfa_replacements,
                &experiment.scope,
                &assignment.variant.overrides,
            );
            let root_override_matches = match &assignment.variant.overrides.rfa {
                Some(RfaOverride::Direct(_)) => experiment
                    .scope
                    .namespace
                    .as_ref()
                    .map_or(true, |namespace| assign::namespace_matches(namespace, &original_rfa)),
                Some(RfaOverride::Replace { old, .. }) => {
                    old == &original_rfa
                        && experiment.scope.namespace.as_ref().map_or(true, |namespace| {
                            assign::namespace_matches(namespace, &original_rfa)
                        })
                }
                None => false,
            };
            if root_override_matches { root_rfa = Some(page_config.rfa.clone()); }

            if assignment.should_set_cookie {
                assignment_cookies.push(assign::assignment_cookie(
                    &cookie_name,
                    &assignment.variant.id,
                ));
            }
        }
    }
    page_config.rfa = root_rfa.unwrap_or(original_rfa);
    rfa_replacements.reverse();

    ResolvedPageConfig {
        page_config,
        rfa_replacements,
        assignment_cookies,
    }
}

fn scope_specificity(scope: &ExperimentScope) -> (u8, usize, u8, usize) {
    let (namespace_kind, namespace_length) = match scope.namespace.as_deref() {
        Some(value) if !value.ends_with(".*") => (2, value.len()),
        Some(value) => (1, value.len()),
        None => (0, 0),
    };
    let (path_kind, path_length) = scope
        .path
        .as_deref()
        .map_or((0, 0), |path| {
            (
                if path.contains('*') { 1 } else { 2 },
                path.chars().filter(|character| *character != '*').count(),
            )
        });
    (namespace_kind, namespace_length, path_kind, path_length)
}

pub async fn register_experiment(
    state: web::Data<AppState>,
    config: web::Json<ExperimentConfigDto>,
) -> HttpResponse {
    config::register_experiment(state, config).await
}

pub async fn get_experiments(state: web::Data<AppState>) -> HttpResponse {
    config::get_experiments(state).await
}

pub async fn reset_config(state: web::Data<AppState>) {
    config::reset_config(state).await;
}
