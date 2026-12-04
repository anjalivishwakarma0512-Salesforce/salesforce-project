import { LightningElement, wire } from 'lwc';
import getTranslatedMessage from '@salesforce/apex/MultilingualLabelController.getTranslatedMessage';

export default class MultilingualMessage2 extends LightningElement {
    selectedLanguage = 'de'; // Default to German ('en_US' for English)
    messageText = '';

    languageOptions = [
        { label: 'English', value: 'en_US' },
        { label: 'German (Deutsch)', value: 'de' }
    ];

    @wire(getTranslatedMessage, { languageCode: '$selectedLanguage' })
    wiredLabel({ error, data }) {
        if (data) {
            this.messageText = data;
        } else if (error) {
            this.messageText = 'Error loading translation';
            console.error(error);
        }
    }

    handleLanguageChange(event) {
        this.selectedLanguage = event.detail.value;
    }
}