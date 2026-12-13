// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
	site: 'https://kiciahook-org.github.io',
	base: '/kicia-api-docs',
	integrations: [
		starlight({
			title: 'KiciaHook Script API',
			customCss: ['./src/styles/theme.css'],
			// Long signatures wrap; without this they scroll under the copy button.
			expressiveCode: { defaultProps: { wrap: true } },
			sidebar: [
				{
					label: 'Guide',
					items: ['getting-started', 'features-and-settings', 'scope', 'examples', 'types'],
				},
				{
					label: 'API reference',
					items: [{ autogenerate: { directory: 'reference' } }],
				},
			],
		}),
	],
});
